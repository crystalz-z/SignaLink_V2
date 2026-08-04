import 'dart:typed_data';

import 'package:camera/camera.dart';

import 'frame_inference_isolate.dart';
import 'tflite_service.dart';

/// One frame's inference result plus the raw 224x224 RGB bytes of the exact
/// (cropped + resized) image that was fed to the model. Deliberately raw,
/// not JPEG-encoded — encoding is comparatively expensive and only worth
/// paying for the rare frame that actually satisfies the Recognition
/// screen's capture gate, not every throttled inference cycle. Callers that
/// want a thumbnail should encode via [encodePreviewJpeg] (ideally through
/// `compute()`) only once they've decided to actually keep this frame.
class FrameRecognition {
  final TFLiteRecognitionResult result;
  final Uint8List previewRgbBytes;

  const FrameRecognition({
    required this.result,
    required this.previewRgbBytes,
  });
}

/// Bridges a live camera frame to the TFLite model. All preprocessing
/// (pixel-format conversion, crop, resize) and the interpreter call itself
/// run in a background isolate — see frame_inference_isolate.dart — so this
/// class's methods are async and safe to call from the UI without blocking
/// the camera preview.
class RecognitionService {
  final TFLiteService tfliteService;

  RecognitionService(this.tfliteService);

  /// Degrees the raw sensor frame must be rotated by to appear upright,
  /// i.e. the active CameraDescription's `sensorOrientation`. CameraPreview
  /// applies this automatically for the live preview, but frames processed
  /// for inference (and for the captured-frame gallery) need it applied
  /// explicitly or they come out sideways.
  int sensorOrientation = 0;

  FrameInferenceWorker? _worker;

  bool get isReady => tfliteService.isReady;

  Future<void> load() async {
    await tfliteService.load();
    _worker = await FrameInferenceWorker.spawn();
  }

  /// Returns null if the model hasn't finished loading yet.
  Future<FrameRecognition?> processFrame(CameraImage image) async {
    final worker = _worker;
    if (!tfliteService.isReady || worker == null) return null;
    final result = await worker.infer(
      FrameInferenceInput.fromCameraImage(
        cameraFrame: RawCameraFrame.fromCameraImage(image),
        sensorOrientation: sensorOrientation,
        interpreterAddress: tfliteService.interpreterAddress,
        labels: tfliteService.labels,
        outputScale: tfliteService.outputScale,
        outputZeroPoint: tfliteService.outputZeroPoint,
      ),
    );
    return FrameRecognition(
      result: TFLiteRecognitionResult(
        letter: result.letter,
        confidence: result.confidence,
      ),
      previewRgbBytes: result.previewRgbBytes,
    );
  }

  /// For platforms (e.g. Windows) that don't deliver a [CameraImage] and
  /// hand back a raw RGBA byte buffer instead. Returns null if the model
  /// hasn't finished loading yet.
  Future<FrameRecognition?> processRgba(
    Uint8List rgbaBytes,
    int width,
    int height,
  ) async {
    final worker = _worker;
    if (!tfliteService.isReady || worker == null) return null;
    final result = await worker.infer(
      FrameInferenceInput.fromRgba(
        rgbaBytes: rgbaBytes,
        rgbaWidth: width,
        rgbaHeight: height,
        interpreterAddress: tfliteService.interpreterAddress,
        labels: tfliteService.labels,
        outputScale: tfliteService.outputScale,
        outputZeroPoint: tfliteService.outputZeroPoint,
      ),
    );
    return FrameRecognition(
      result: TFLiteRecognitionResult(
        letter: result.letter,
        confidence: result.confidence,
      ),
      previewRgbBytes: result.previewRgbBytes,
    );
  }

  void dispose() {
    _worker?.dispose();
    _worker = null;
    tfliteService.dispose();
  }
}
