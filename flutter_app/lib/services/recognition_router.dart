import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show compute, debugPrint, kDebugMode;
import 'package:hand_landmarker/hand_landmarker.dart' show Landmark;

import 'frame_inference_isolate.dart'
    show RawCameraFrame, cameraFrameToCroppedRgb;
import 'landmark_tflite_service.dart';
import 'mediapipe_service.dart';
import 'recognition_service.dart';
import 'tflite_service.dart';
import 'windows_landmark_isolate.dart';
import 'windows_landmark_service.dart';

/// Label reported when a landmark pipeline finds no hand in a frame.
/// Deliberately identical to the CNN model's own "nothing" output class
/// (see tflite_service.dart's doc comment and recognition_screen.dart's
/// `_nonLetterClasses`), so the screen's capture gate treats every
/// pipeline's "nothing" state the same way without needing to know which
/// pipeline produced it.
const _nothingLabel = 'nothing';

/// TEMP-DIAGNOSTIC: report only, no fix — a single shared print used by
/// both [RecognitionRouter.processFrame] (Android) and
/// [RecognitionRouter.processRgba] (Windows) so the two platforms' raw,
/// post-normalization 63-float vectors are directly diffable: same label,
/// same formatting, same call site style, for whichever platform is
/// running. Confirms/denies whether the two normalization code paths
/// (mediapipe_service.dart vs windows_landmark_service.dart) actually
/// produce comparable-scale output for a similar hand pose.
void _logNormalizedLandmarks(String platform, List<double> landmarks) {
  if (!kDebugMode) return;
  final formatted = landmarks.map((v) => v.toStringAsFixed(4)).join(',');
  debugPrint('[NORM-63][$platform] len=${landmarks.length} [$formatted]');
}

/// Picks the ASL recognition pipeline for the current platform and exposes
/// it through the same interface as [RecognitionService] — `load()`,
/// `sensorOrientation`, `processFrame()`, `processRgba()`, `dispose()` — so
/// recognition_screen.dart doesn't need changes to consume it beyond
/// swapping which service it constructs:
///
/// - Android: MediaPipe hand-landmark detection (mediapipe_service.dart),
///   native via the `hand_landmarker` JNI plugin, feeding the landmark
///   classifier (landmark_tflite_service.dart).
/// - Windows: the same two-stage landmark pipeline, but with landmarks
///   extracted by a pure-Dart/TFLite reimplementation (palm detection +
///   hand landmark regression — see windows_landmark_service.dart) instead
///   of native MediaPipe, since `hand_landmarker` has no Windows binding.
///   Feeds the *same* landmark classifier as Android.
/// - Anything else (iOS): the CNN pipeline (tflite_service.dart +
///   frame_inference_isolate.dart), unchanged — no landmark extractor
///   exists for that platform yet.
///
/// Both landmark pipelines finding no hand at all *is* the "nothing" state
/// for them (the landmark classifier has no "nothing" class — see
/// mediapipe_service.dart), reported here as [_nothingLabel] so it flows
/// through the existing capture-gate check unchanged regardless of which
/// pipeline produced it.
///
/// [FrameRecognition.previewRgbBytes] on the MediaPipe path is a cheap
/// zeroed placeholder for every *processed* frame (see [_blankPreview]),
/// since MediaPipe detection doesn't produce a cropped/resized RGB buffer
/// as an inference byproduct the way the CNN pipeline's preprocessing does,
/// and running that conversion on every throttled frame would be wasted
/// work — only ~1 in several ever gets kept. [buildCapturePreviewRgb] does
/// the real conversion instead, lazily, only for the frame that actually
/// gets captured. The Windows landmark pipeline is cheap enough there that
/// [WindowsLandmarkService] just builds its crop eagerly every frame
/// instead (see its own doc comment).
class RecognitionRouter {
  RecognitionRouter()
    : _useMediaPipe = Platform.isAndroid,
      _useWindowsLandmark = Platform.isWindows,
      _cnnService = (Platform.isAndroid || Platform.isWindows)
          ? null
          : RecognitionService(TFLiteService());

  final bool _useMediaPipe;
  final bool _useWindowsLandmark;
  final RecognitionService? _cnnService;

  MediaPipeService? _mediaPipeService;
  WindowsLandmarkService? _windowsLandmarkService;
  WindowsLandmarkIsolateWorker? _windowsLandmarkWorker;
  LandmarkTFLiteService? _landmarkService;

  /// The most recently processed frame's raw camera data, tracked only on
  /// the MediaPipe (Android) path — see [buildCapturePreviewRgb].
  RawCameraFrame? _lastRawFrame;

  /// The most recently built hand crop from the Windows landmark isolate
  /// worker — see [buildCapturePreviewRgb]. Extraction now runs inside
  /// [WindowsLandmarkIsolateWorker]'s background isolate, on its own copy
  /// of [WindowsLandmarkService], so this router's own
  /// `_windowsLandmarkService.lastCroppedRgb` (main-isolate instance) is
  /// never updated after each frame — this field is, from the worker's
  /// per-call result instead.
  Uint8List? _lastWindowsCroppedRgb;

  int _sensorOrientation = 0;

  /// See [RecognitionService.sensorOrientation]. Forwarded straight through
  /// to the CNN service when active; on the MediaPipe path it's passed to
  /// [MediaPipeService.extractLandmarks] per frame instead. Windows'
  /// camera_windows_patched frames arrive already upright, so the Windows
  /// landmark pipeline never reads this (see windows_landmark_service.dart).
  int get sensorOrientation => _sensorOrientation;

  set sensorOrientation(int value) {
    _sensorOrientation = value;
    _cnnService?.sensorOrientation = value;
  }

  bool get isReady {
    if (_useMediaPipe) {
      return (_mediaPipeService?.isReady ?? false) &&
          (_landmarkService?.isReady ?? false);
    }
    if (_useWindowsLandmark) {
      return (_windowsLandmarkService?.isReady ?? false) &&
          (_landmarkService?.isReady ?? false);
    }
    return _cnnService?.isReady ?? false;
  }

  /// See [MediaPipeService.lastLandmarks] — raw per-landmark points from the
  /// most recent frame, for the debug overlay only. Always null on iOS (no
  /// landmark pipeline there) and on Windows (the pure-Dart landmark
  /// pipeline doesn't populate this — see windows_landmark_service.dart),
  /// and null on Android whenever no hand was detected in the last
  /// processed frame.
  List<Landmark>? get lastLandmarks => _mediaPipeService?.lastLandmarks;

  Future<void> load() async {
    if (_useMediaPipe) {
      final mediaPipeService = MediaPipeService();
      final landmarkService = LandmarkTFLiteService();
      await mediaPipeService.load();
      await landmarkService.load();
      _mediaPipeService = mediaPipeService;
      _landmarkService = landmarkService;
    } else if (_useWindowsLandmark) {
      final windowsLandmarkService = WindowsLandmarkService();
      final landmarkService = LandmarkTFLiteService();
      await windowsLandmarkService.load();
      await landmarkService.load();
      _windowsLandmarkService = windowsLandmarkService;
      _landmarkService = landmarkService;
      // Off the UI isolate — see WindowsLandmarkIsolateWorker's doc comment.
      _windowsLandmarkWorker = await WindowsLandmarkIsolateWorker.spawn(
        windowsLandmarkService,
      );
    } else {
      await _cnnService!.load();
    }
  }

  /// Android/iOS entry point (camera plugin's `CameraImage` stream). On
  /// Android this runs the MediaPipe pipeline; elsewhere it delegates
  /// straight to the CNN pipeline, identically to calling
  /// [RecognitionService.processFrame] directly. Windows never streams
  /// `CameraImage`s (see [processRgba]), so this is never called there.
  Future<FrameRecognition?> processFrame(CameraImage image) async {
    if (!_useMediaPipe) {
      return _cnnService?.processFrame(image);
    }

    final mediaPipeService = _mediaPipeService;
    final landmarkService = _landmarkService;
    if (mediaPipeService == null || landmarkService == null) return null;

    _lastRawFrame = RawCameraFrame.fromCameraImage(image);

    final landmarks = await mediaPipeService.extractLandmarks(
      image,
      _sensorOrientation,
    );
    if (landmarks != null) _logNormalizedLandmarks('android', landmarks);
    if (landmarks == null) {
      return FrameRecognition(
        result: const TFLiteRecognitionResult(
          letter: _nothingLabel,
          confidence: 1.0,
        ),
        previewRgbBytes: _blankPreview,
      );
    }

    final result = landmarkService.classify(landmarks);
    return FrameRecognition(
      result: TFLiteRecognitionResult(
        letter: result.letter,
        confidence: result.confidence,
      ),
      previewRgbBytes: _blankPreview,
    );
  }

  /// Builds a real cropped/resized RGB thumbnail for a just-captured letter.
  /// On the CNN pipeline, [fallbackRgbBytes] is already a real crop
  /// (produced as an inference byproduct — see frame_inference_isolate.dart)
  /// and is returned as-is. On the Android MediaPipe pipeline, this lazily
  /// converts the most recently seen camera frame instead, off the UI
  /// isolate via `compute()` — deliberately only done here, at actual
  /// capture-lock-in time, not on every processed frame. On Windows,
  /// [WindowsLandmarkService] already built a real hand-crop thumbnail as
  /// part of normal per-frame processing (see its `lastCroppedRgb`), so
  /// this just reuses that instead of a lazy re-crop.
  Future<Uint8List> buildCapturePreviewRgb(Uint8List fallbackRgbBytes) async {
    if (_useWindowsLandmark) {
      return _lastWindowsCroppedRgb ?? fallbackRgbBytes;
    }
    if (!_useMediaPipe) return fallbackRgbBytes;
    final rawFrame = _lastRawFrame;
    if (rawFrame == null) return fallbackRgbBytes;
    return compute(cameraFrameToCroppedRgb, (rawFrame, _sensorOrientation));
  }

  /// Windows entry point (raw RGBA bytes from the patched camera_windows
  /// fork) — runs the pure-Dart landmark pipeline there, feeding the same
  /// classifier Android's native MediaPipe pipeline uses. Elsewhere (iOS),
  /// delegates to the CNN pipeline via [RecognitionService.processRgba].
  Future<FrameRecognition?> processRgba(
    Uint8List rgbaBytes,
    int width,
    int height,
  ) async {
    if (!_useWindowsLandmark) {
      return _cnnService?.processRgba(rgbaBytes, width, height);
    }

    final worker = _windowsLandmarkWorker;
    final landmarkService = _landmarkService;
    if (worker == null || landmarkService == null) {
      return null;
    }

    final (landmarks, croppedRgb) = await worker.extractLandmarks(
      rgbaBytes,
      width,
      height,
    );
    _lastWindowsCroppedRgb = croppedRgb;
    if (landmarks != null) _logNormalizedLandmarks('windows', landmarks);
    if (landmarks == null) {
      return FrameRecognition(
        result: const TFLiteRecognitionResult(
          letter: _nothingLabel,
          confidence: 1.0,
        ),
        previewRgbBytes: _blankPreview,
      );
    }

    final result = landmarkService.classify(landmarks);
    return FrameRecognition(
      result: TFLiteRecognitionResult(
        letter: result.letter,
        confidence: result.confidence,
      ),
      previewRgbBytes: _blankPreview,
    );
  }

  void dispose() {
    _cnnService?.dispose();
    _mediaPipeService?.dispose();
    _windowsLandmarkService?.dispose();
    _windowsLandmarkWorker?.dispose();
    _landmarkService?.dispose();
  }
}

/// Correctly-sized (matches [TFLiteService.inputSize] squared × RGB) zeroed
/// buffer so [encodePreviewJpeg] doesn't crash on a wrong-length input when
/// called for a landmark-path capture whose real crop isn't available for
/// some reason — see the class doc's "Known limitation" note.
final Uint8List _blankPreview = Uint8List(
  TFLiteService.inputSize * TFLiteService.inputSize * 3,
);
