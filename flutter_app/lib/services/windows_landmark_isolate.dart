import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:tflite_flutter/tflite_flutter.dart';

import 'windows_landmark_service.dart';

/// Runs [WindowsLandmarkService.extractLandmarks] on a single, persistent
/// background isolate — spawned once and reused for every frame — so the
/// UI isolate (and the camera preview it renders) never blocks on the
/// palm-detection + hand-landmark pipeline's TFLite `invoke()` calls and
/// per-pixel warping math.
///
/// Mirrors frame_inference_isolate.dart's `FrameInferenceWorker` design
/// (persistent isolate, reattached `Interpreter`s via `fromAddress` rather
/// than reloading from assets — asset loading needs the Flutter binding,
/// which a plain spawned isolate doesn't have). The two interpreters are
/// loaded once on the calling (UI) isolate via [WindowsLandmarkService.load]
/// as before; only their native addresses cross the isolate boundary,
/// which stays valid since isolates share process memory.
///
/// Android's native MediaPipe path (mediapipe_service.dart) has no
/// equivalent migration: its JNI bindings aren't set up to be reattached
/// from a second isolate the way `Interpreter.fromAddress` is (see that
/// file's doc comment) — this class only applies to the Windows pipeline.
class WindowsLandmarkIsolateWorker {
  WindowsLandmarkIsolateWorker._();

  static Future<WindowsLandmarkIsolateWorker> spawn(
    WindowsLandmarkService loadedService,
  ) async {
    final worker = WindowsLandmarkIsolateWorker._();
    await worker._init(loadedService);
    return worker;
  }

  final ReceivePort _receivePort = ReceivePort();
  late final SendPort _sendPort;
  late final Isolate _isolate;
  Completer<_WindowsLandmarkOutput>? _pending;

  Future<void> _init(WindowsLandmarkService loadedService) async {
    final readyCompleter = Completer<SendPort>();
    _receivePort.listen((message) {
      if (message is SendPort) {
        readyCompleter.complete(message);
      } else if (message is _WindowsLandmarkOutput) {
        _pending?.complete(message);
        _pending = null;
      } else if (message is _WindowsLandmarkError) {
        _pending?.completeError(StateError(message.error));
        _pending = null;
      }
    });
    _isolate = await Isolate.spawn(_isolateMain, _receivePort.sendPort);
    _sendPort = await readyCompleter.future;

    final palmAddress = loadedService.palmInterpreterAddress;
    final handAddress = loadedService.handInterpreterAddress;
    if (palmAddress == null || handAddress == null) {
      throw StateError(
        'WindowsLandmarkIsolateWorker.spawn requires an already-loaded '
        'WindowsLandmarkService',
      );
    }
    _sendPort.send(_InterpreterAddresses(palmAddress, handAddress));
  }

  /// Only one extraction may be in flight at a time; callers (the
  /// Recognition screen) already gate this with a busy flag before calling
  /// in — see [RecognitionRouter.processRgba].
  Future<(List<double>?, Uint8List?)> extractLandmarks(
    Uint8List rgba,
    int width,
    int height,
  ) async {
    if (_pending != null) {
      throw StateError(
        'WindowsLandmarkIsolateWorker.extractLandmarks() already in progress',
      );
    }
    final completer = Completer<_WindowsLandmarkOutput>();
    _pending = completer;
    _sendPort.send(_WindowsLandmarkInput(rgba, width, height));
    final result = await completer.future;
    return (result.landmarks, result.croppedRgb);
  }

  void dispose() {
    _isolate.kill(priority: Isolate.immediate);
    _receivePort.close();
  }

  static void _isolateMain(SendPort sendPort) {
    final port = ReceivePort();
    sendPort.send(port.sendPort);
    WindowsLandmarkService? service;
    port.listen((message) {
      if (message is _InterpreterAddresses) {
        final palm = Interpreter.fromAddress(
          message.palmAddress,
          allocated: true,
        );
        final hand = Interpreter.fromAddress(
          message.handAddress,
          allocated: true,
        );
        service = WindowsLandmarkService()..loadFromInterpreters(palm, hand);
        return;
      }
      if (message is! _WindowsLandmarkInput) return;
      try {
        final svc = service;
        if (svc == null) {
          throw StateError('Interpreters not yet attached');
        }
        final landmarks = svc.extractLandmarks(
          message.rgba,
          message.width,
          message.height,
        );
        sendPort.send(_WindowsLandmarkOutput(landmarks, svc.lastCroppedRgb));
      } catch (e) {
        sendPort.send(_WindowsLandmarkError(e.toString()));
      }
    });
  }
}

class _InterpreterAddresses {
  final int palmAddress;
  final int handAddress;
  const _InterpreterAddresses(this.palmAddress, this.handAddress);
}

class _WindowsLandmarkInput {
  final Uint8List rgba;
  final int width;
  final int height;
  const _WindowsLandmarkInput(this.rgba, this.width, this.height);
}

class _WindowsLandmarkOutput {
  final List<double>? landmarks;
  final Uint8List? croppedRgb;
  const _WindowsLandmarkOutput(this.landmarks, this.croppedRgb);
}

class _WindowsLandmarkError {
  final String error;
  const _WindowsLandmarkError(this.error);
}
