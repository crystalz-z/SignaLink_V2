import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:hand_landmarker/hand_landmarker.dart' show Landmark;

import 'frame_inference_isolate.dart'
    show RawCameraFrame, cameraFrameToCroppedRgb;
import 'landmark_tflite_service.dart';
import 'mediapipe_service.dart';
import 'recognition_service.dart';
import 'tflite_service.dart';

/// Label reported when the MediaPipe pipeline finds no hand in a frame.
/// Deliberately identical to the CNN model's own "nothing" output class
/// (see tflite_service.dart's doc comment and recognition_screen.dart's
/// `_nonLetterClasses`), so the screen's capture gate treats both
/// pipelines' "nothing" state the same way without needing to know which
/// pipeline produced it.
const _nothingLabel = 'nothing';

/// Picks the ASL recognition pipeline for the current platform and exposes
/// it through the same interface as [RecognitionService] — `load()`,
/// `sensorOrientation`, `processFrame()`, `processRgba()`, `dispose()` — so
/// recognition_screen.dart doesn't need changes to consume it beyond
/// swapping which service it constructs:
///
/// - Android: MediaPipe hand-landmark detection (mediapipe_service.dart)
///   feeding the landmark classifier (landmark_tflite_service.dart).
///   MediaPipe finding no hand at all *is* the "nothing" state for this
///   pipeline (the landmark model has no "nothing" class — see
///   mediapipe_service.dart), reported here as [_nothingLabel] so it flows
///   through the existing capture-gate check unchanged.
/// - iOS/Windows: the existing CNN pipeline (tflite_service.dart +
///   frame_inference_isolate.dart), unchanged. The `hand_landmarker` plugin
///   the MediaPipe pipeline depends on is Android-only.
///
/// [FrameRecognition.previewRgbBytes] on the MediaPipe path is a cheap
/// zeroed placeholder for every *processed* frame (see [_blankPreview]),
/// since MediaPipe detection doesn't produce a cropped/resized RGB buffer
/// as an inference byproduct the way the CNN pipeline's preprocessing does,
/// and running that conversion on every throttled frame would be wasted
/// work — only ~1 in several ever gets kept. [buildCapturePreviewRgb] does
/// the real conversion instead, lazily, only for the frame that actually
/// gets captured.
class RecognitionRouter {
  RecognitionRouter()
    : _useMediaPipe = Platform.isAndroid,
      _cnnService = Platform.isAndroid ? null : RecognitionService(
        TFLiteService(),
      );

  final bool _useMediaPipe;
  final RecognitionService? _cnnService;

  MediaPipeService? _mediaPipeService;
  LandmarkTFLiteService? _landmarkService;

  /// The most recently processed frame's raw camera data, tracked only on
  /// the MediaPipe path — see [buildCapturePreviewRgb].
  RawCameraFrame? _lastRawFrame;

  int _sensorOrientation = 0;

  /// See [RecognitionService.sensorOrientation]. Forwarded straight through
  /// to the CNN service when active; on the MediaPipe path it's passed to
  /// [MediaPipeService.extractLandmarks] per frame instead.
  int get sensorOrientation => _sensorOrientation;

  set sensorOrientation(int value) {
    _sensorOrientation = value;
    _cnnService?.sensorOrientation = value;
  }

  bool get isReady => _useMediaPipe
      ? (_mediaPipeService?.isReady ?? false) &&
            (_landmarkService?.isReady ?? false)
      : (_cnnService?.isReady ?? false);

  /// See [MediaPipeService.lastLandmarks] — raw per-landmark points from the
  /// most recent frame, for the debug overlay only. Always null on
  /// iOS/Windows (no [MediaPipeService] there) and null on Android whenever
  /// no hand was detected in the last processed frame.
  List<Landmark>? get lastLandmarks => _mediaPipeService?.lastLandmarks;

  Future<void> load() async {
    if (_useMediaPipe) {
      final mediaPipeService = MediaPipeService();
      final landmarkService = LandmarkTFLiteService();
      await mediaPipeService.load();
      await landmarkService.load();
      _mediaPipeService = mediaPipeService;
      _landmarkService = landmarkService;
    } else {
      await _cnnService!.load();
    }
  }

  /// Android/iOS entry point (camera plugin's `CameraImage` stream). On
  /// Android this runs the MediaPipe pipeline; elsewhere it delegates
  /// straight to the CNN pipeline, identically to calling
  /// [RecognitionService.processFrame] directly.
  Future<FrameRecognition?> processFrame(CameraImage image) async {
    if (!_useMediaPipe) {
      return _cnnService!.processFrame(image);
    }

    final mediaPipeService = _mediaPipeService;
    final landmarkService = _landmarkService;
    if (mediaPipeService == null || landmarkService == null) return null;

    _lastRawFrame = RawCameraFrame.fromCameraImage(image);

    final landmarks = await mediaPipeService.extractLandmarks(
      image,
      _sensorOrientation,
    );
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
  /// and is returned as-is. On the MediaPipe pipeline, this lazily converts
  /// the most recently seen camera frame instead, off the UI isolate via
  /// `compute()` — deliberately only done here, at actual capture-lock-in
  /// time (at most a few times a minute), not on every processed frame; see
  /// the class doc for why running this per-frame would be wasted work on
  /// budget hardware.
  Future<Uint8List> buildCapturePreviewRgb(Uint8List fallbackRgbBytes) async {
    if (!_useMediaPipe) return fallbackRgbBytes;
    final rawFrame = _lastRawFrame;
    if (rawFrame == null) return fallbackRgbBytes;
    return compute(cameraFrameToCroppedRgb, (rawFrame, _sensorOrientation));
  }

  /// Windows entry point (raw RGBA bytes from the patched camera_windows
  /// fork) — CNN pipeline only. The MediaPipe pipeline never runs on
  /// Windows, so this always delegates to [RecognitionService.processRgba].
  Future<FrameRecognition?> processRgba(
    Uint8List rgbaBytes,
    int width,
    int height,
  ) {
    return _cnnService!.processRgba(rgbaBytes, width, height);
  }

  void dispose() {
    _cnnService?.dispose();
    _mediaPipeService?.dispose();
    _landmarkService?.dispose();
  }
}

/// Correctly-sized (matches [TFLiteService.inputSize] squared × RGB) zeroed
/// buffer so [encodePreviewJpeg] doesn't crash on a wrong-length input when
/// called for a MediaPipe-path capture — see the class doc's "Known
/// limitation" note.
final Uint8List _blankPreview = Uint8List(
  TFLiteService.inputSize * TFLiteService.inputSize * 3,
);
