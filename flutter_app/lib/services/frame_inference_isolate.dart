import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'tflite_service.dart';

/// Raw, isolate-sendable snapshot of a [CameraImage]'s pixel planes. Camera
/// plugin objects aren't guaranteed sendable across an isolate boundary, so
/// the plane bytes/strides are extracted on the calling (UI) side first.
class RawCameraFrame {
  final int width;
  final int height;
  final bool isBgra; // false => yuv420
  final List<Uint8List> planeBytes;
  final List<int> planeBytesPerRow;
  final List<int> planeBytesPerPixel;

  const RawCameraFrame({
    required this.width,
    required this.height,
    required this.isBgra,
    required this.planeBytes,
    required this.planeBytesPerRow,
    required this.planeBytesPerPixel,
  });

  factory RawCameraFrame.fromCameraImage(CameraImage image) {
    return RawCameraFrame(
      width: image.width,
      height: image.height,
      isBgra: image.format.group == ImageFormatGroup.bgra8888,
      planeBytes: [for (final p in image.planes) p.bytes],
      planeBytesPerRow: [for (final p in image.planes) p.bytesPerRow],
      planeBytesPerPixel: [for (final p in image.planes) p.bytesPerPixel ?? 0],
    );
  }
}

/// Everything a background isolate needs to preprocess one frame and run
/// inference, without holding a reference to anything tied to the calling
/// isolate (CameraController, widgets, etc). The live [Interpreter] itself
/// is reattached from its native pointer address, which stays valid across
/// isolates since they share the same process memory.
class FrameInferenceInput {
  final RawCameraFrame? cameraFrame;
  final Uint8List? rgbaBytes;
  final int? rgbaWidth;
  final int? rgbaHeight;
  final int sensorOrientation;
  final int interpreterAddress;
  final List<String> labels;
  final double outputScale;
  final int outputZeroPoint;

  const FrameInferenceInput.fromCameraImage({
    required RawCameraFrame this.cameraFrame,
    required this.sensorOrientation,
    required this.interpreterAddress,
    required this.labels,
    required this.outputScale,
    required this.outputZeroPoint,
  }) : rgbaBytes = null,
       rgbaWidth = null,
       rgbaHeight = null;

  const FrameInferenceInput.fromRgba({
    required Uint8List this.rgbaBytes,
    required int this.rgbaWidth,
    required int this.rgbaHeight,
    required this.interpreterAddress,
    required this.labels,
    required this.outputScale,
    required this.outputZeroPoint,
  }) : cameraFrame = null,
       sensorOrientation = 0;
}

class FrameInferenceResult {
  final String letter;
  final double confidence;

  /// Raw 224x224 RGB bytes of the exact (cropped + resized) image that was
  /// fed to the model — cheap to produce (it's just the same buffer
  /// `setTo` on the input tensor). Deliberately NOT JPEG-encoded here: that
  /// encode only needs to happen for the rare frame that actually satisfies
  /// the capture gate, not on every throttled inference cycle. See
  /// [encodePreviewJpeg].
  final Uint8List previewRgbBytes;

  const FrameInferenceResult({
    required this.letter,
    required this.confidence,
    required this.previewRgbBytes,
  });
}

/// JPEG-encodes a raw 224x224 RGB preview buffer on demand. Meant to be run
/// via `compute()` from the UI isolate, and only when the Recognition
/// screen's capture gate actually fires (a handful of times per session) —
/// encoding used to happen unconditionally on every inference cycle
/// (~4x/second) inside [_runFrameInference], which was pure wasted work for
/// the vast majority of frames that never get captured.
Uint8List encodePreviewJpeg(Uint8List rgbBytes) {
  final image = img.Image.fromBytes(
    width: TFLiteService.inputSize,
    height: TFLiteService.inputSize,
    bytes: rgbBytes.buffer,
    bytesOffset: rgbBytes.offsetInBytes,
    numChannels: 3,
    order: img.ChannelOrder.rgb,
  );
  return Uint8List.fromList(img.encodeJpg(image, quality: 85));
}

/// Converts a single raw camera frame into the same center-cropped, resized
/// RGB buffer [_runFrameInference] produces for CNN inference — factored
/// out so the MediaPipe pipeline (see recognition_router.dart's
/// `buildCapturePreviewRgb`), which doesn't need an RGB buffer for
/// inference itself, can still produce a real captured-frame thumbnail
/// without duplicating the crop/resize math. Takes a positional record
/// `(cameraFrame, sensorOrientation)` — a single-argument shape — so it can
/// be called via `compute()` directly, off the UI isolate, since this is
/// only ever invoked at capture-lock-in time (not per-frame) but still
/// does real per-pixel YUV conversion work worth keeping off the UI thread.
Uint8List cameraFrameToCroppedRgb((RawCameraFrame, int) args) {
  final (cameraFrame, sensorOrientation) = args;
  var rgbImage = _toRgbImage(cameraFrame);
  if (sensorOrientation != 0) {
    rgbImage = img.copyRotate(rgbImage, angle: sensorOrientation);
  }
  final side = rgbImage.width < rgbImage.height
      ? rgbImage.width
      : rgbImage.height;
  final cropped = img.copyCrop(
    rgbImage,
    x: (rgbImage.width - side) ~/ 2,
    y: (rgbImage.height - side) ~/ 2,
    width: side,
    height: side,
  );
  final resized = img.copyResize(
    cropped,
    width: TFLiteService.inputSize,
    height: TFLiteService.inputSize,
    interpolation: img.Interpolation.linear,
  );
  return resized.getBytes(order: img.ChannelOrder.rgb);
}

/// Runs frame preprocessing and inference on a single, persistent background
/// isolate — spawned once and reused for every frame — so the UI isolate
/// (and the camera preview it renders) never blocks on image conversion,
/// resizing, or `interpreter.invoke()`.
///
/// This mirrors tflite_flutter's own `IsolateInterpreter` design (a
/// long-lived isolate reused via message-passing) rather than spawning a
/// fresh isolate per frame via `Isolate.run()`: spawning fresh each time was
/// tried first and reliably produced a frozen, input-independent output —
/// every frame decoded to the same prediction at the same confidence,
/// even though the preprocessed bytes fed in were verifiably different per
/// frame. Reattaching an `Interpreter.fromAddress` repeatedly across
/// short-lived isolates isn't a pattern the package's own code exercises;
/// one persistent isolate reusing one reattached `Interpreter` is.
class FrameInferenceWorker {
  FrameInferenceWorker._();

  static Future<FrameInferenceWorker> spawn() async {
    final worker = FrameInferenceWorker._();
    await worker._init();
    return worker;
  }

  final ReceivePort _receivePort = ReceivePort();
  late final SendPort _sendPort;
  late final Isolate _isolate;
  Completer<FrameInferenceResult>? _pending;

  Future<void> _init() async {
    final readyCompleter = Completer<SendPort>();
    _receivePort.listen((message) {
      if (message is SendPort) {
        readyCompleter.complete(message);
      } else if (message is FrameInferenceResult) {
        _pending?.complete(message);
        _pending = null;
      } else if (message is _FrameInferenceError) {
        _pending?.completeError(StateError(message.error));
        _pending = null;
      }
    });
    _isolate = await Isolate.spawn(_isolateMain, _receivePort.sendPort);
    _sendPort = await readyCompleter.future;
  }

  /// Only one inference may be in flight at a time; callers (the Recognition
  /// screen) already gate this with a busy flag before calling in.
  Future<FrameInferenceResult> infer(FrameInferenceInput input) {
    if (_pending != null) {
      throw StateError('FrameInferenceWorker.infer() already in progress');
    }
    final completer = Completer<FrameInferenceResult>();
    _pending = completer;
    _sendPort.send(input);
    return completer.future;
  }

  void dispose() {
    _isolate.kill(priority: Isolate.immediate);
    _receivePort.close();
  }

  static void _isolateMain(SendPort sendPort) {
    final port = ReceivePort();
    sendPort.send(port.sendPort);
    Interpreter? interpreter;
    port.listen((message) {
      if (message is! FrameInferenceInput) return;
      try {
        interpreter ??= Interpreter.fromAddress(
          message.interpreterAddress,
          allocated: true,
        );
        sendPort.send(_runFrameInference(message, interpreter!));
      } catch (e) {
        sendPort.send(_FrameInferenceError(e.toString()));
      }
    });
  }
}

class _FrameInferenceError {
  final String error;
  const _FrameInferenceError(this.error);
}

FrameInferenceResult _runFrameInference(
  FrameInferenceInput input,
  Interpreter interpreter,
) {
  img.Image rgbImage;
  final cameraFrame = input.cameraFrame;
  if (cameraFrame != null) {
    rgbImage = _toRgbImage(cameraFrame);
    if (input.sensorOrientation != 0) {
      rgbImage = img.copyRotate(rgbImage, angle: input.sensorOrientation);
    }
  } else {
    rgbImage = img.Image.fromBytes(
      width: input.rgbaWidth!,
      height: input.rgbaHeight!,
      bytes: input.rgbaBytes!.buffer,
      bytesOffset: input.rgbaBytes!.offsetInBytes,
      numChannels: 4,
      order: img.ChannelOrder.rgba,
    );
  }

  // The training set is square 200x200 crops; a live camera frame usually
  // isn't square, and resizing it straight to the model's square input
  // would squash the aspect ratio and distort the hand's shape. Center-crop
  // to a square first so only the resize's *scale* changes, not the shape.
  final side = rgbImage.width < rgbImage.height
      ? rgbImage.width
      : rgbImage.height;
  final cropped = img.copyCrop(
    rgbImage,
    x: (rgbImage.width - side) ~/ 2,
    y: (rgbImage.height - side) ~/ 2,
    width: side,
    height: side,
  );

  final resized = img.copyResize(
    cropped,
    width: TFLiteService.inputSize,
    height: TFLiteService.inputSize,
    interpolation: img.Interpolation.linear,
  );
  final rgbBytes = resized.getBytes(order: img.ChannelOrder.rgb);

  interpreter.getInputTensor(0).setTo(rgbBytes);
  interpreter.invoke();
  final output = interpreter.getOutputTensor(0).data;

  var bestIndex = 0;
  var bestValue = 0;
  for (var i = 0; i < output.length; i++) {
    if (output[i] > bestValue) {
      bestValue = output[i];
      bestIndex = i;
    }
  }
  final confidence = ((bestValue - input.outputZeroPoint) * input.outputScale)
      .clamp(0.0, 1.0);
  final letter = bestIndex < input.labels.length
      ? input.labels[bestIndex]
      : '?';

  return FrameInferenceResult(
    letter: letter,
    confidence: confidence,
    previewRgbBytes: rgbBytes,
  );
}

img.Image _toRgbImage(RawCameraFrame frame) {
  return frame.isBgra ? _convertBGRA8888(frame) : _convertYUV420(frame);
}

img.Image _convertYUV420(RawCameraFrame frame) {
  final width = frame.width;
  final height = frame.height;
  final rgbImage = img.Image(width: width, height: height);

  final yBytes = frame.planeBytes[0];
  final uBytes = frame.planeBytes[1];
  final vBytes = frame.planeBytes[2];
  final yRowStride = frame.planeBytesPerRow[0];
  final uvRowStride = frame.planeBytesPerRow[1];
  final uvPixelStride = frame.planeBytesPerPixel[1] == 0
      ? 1
      : frame.planeBytesPerPixel[1];

  for (var h = 0; h < height; h++) {
    final yRow = h * yRowStride;
    final uvRow = (h >> 1) * uvRowStride;
    for (var w = 0; w < width; w++) {
      final uvIndex = uvRow + (w >> 1) * uvPixelStride;

      final y = yBytes[yRow + w];
      final u = uBytes[uvIndex];
      final v = vBytes[uvIndex];

      final r = (y + 1.402 * (v - 128)).round().clamp(0, 255);
      final g = (y - 0.344136 * (u - 128) - 0.714136 * (v - 128))
          .round()
          .clamp(0, 255);
      final b = (y + 1.772 * (u - 128)).round().clamp(0, 255);

      rgbImage.setPixelRgb(w, h, r, g, b);
    }
  }
  return rgbImage;
}

img.Image _convertBGRA8888(RawCameraFrame frame) {
  final bytes = frame.planeBytes[0];
  return img.Image.fromBytes(
    width: frame.width,
    height: frame.height,
    bytes: bytes.buffer,
    bytesOffset: bytes.offsetInBytes,
    rowStride: frame.planeBytesPerRow[0],
    numChannels: 4,
    order: img.ChannelOrder.bgra,
  );
}
