import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:hand_landmarker/hand_landmarker.dart';

/// Wraps the on-device MediaPipe Hand Landmarker task (via the
/// `hand_landmarker` plugin, a JNI bridge to Google's native MediaPipe Tasks
/// library) to extract a normalized hand-landmark vector from live camera
/// frames.
///
/// Android only — the plugin has no iOS or Windows binding. See
/// recognition_router.dart for how platforms are routed; iOS and Windows
/// stay on the CNN pipeline (tflite_service.dart + frame_inference_isolate.dart).
///
/// [HandLandmarkerPlugin.detect] is a synchronous JNI call — it decodes the
/// camera frame's YUV planes and blocks the calling isolate until native
/// MediaPipe inference returns, unlike the CNN pipeline, which offloads
/// preprocessing/invoke to a background isolate (see
/// frame_inference_isolate.dart). The plugin's generated JNI bindings
/// aren't set up to be reattached from a second isolate the way
/// tflite_flutter's `Interpreter.fromAddress` is, so this runs on whichever
/// isolate calls it — in practice the UI isolate, via the camera plugin's
/// frame-stream callback.
class MediaPipeService {
  static const _numHands = 1;
  static const _minDetectionConfidence = 0.6;

  /// Landmark count MediaPipe Hands always returns per detected hand.
  static const landmarkCount = 21;

  HandLandmarkerPlugin? _plugin;
  List<Landmark>? _lastLandmarks;
  String _lastHandedness = 'Unknown';

  bool get isReady => _plugin != null;

  /// Raw MediaPipe handedness label from the most recent detection — debug
  /// use only (see recognition_screen.dart's on-screen debug readout).
  String get lastHandedness => _lastHandedness;

  /// Raw per-landmark points (x/y normalized [0,1] against the upright
  /// image MediaPipe actually processed, z relative depth, no wrist
  /// subtraction) from the most recent [extractLandmarks] call — null if
  /// that call found no hand. Exists purely for the debug landmark overlay
  /// (see recognition_screen.dart): [extractLandmarks]'s own return value
  /// is the wrist-normalized, flattened vector the classifier needs, which
  /// isn't usable for drawing points back onto the camera preview.
  List<Landmark>? get lastLandmarks => _lastLandmarks;

  Future<void> load() async {
    _plugin = HandLandmarkerPlugin.create(
      numHands: _numHands,
      minHandDetectionConfidence: _minDetectionConfidence,
      delegate: HandLandmarkerDelegate.gpu,
    );
  }

  /// Runs hand detection on a single camera frame and returns a 63-float
  /// vector (21 landmarks × x/y/z) normalized relative to the wrist
  /// landmark, matching the landmark classifier's training-time
  /// normalization exactly.
  ///
  /// Returns null when MediaPipe finds no hand in the frame at all — that
  /// null itself IS the "nothing" state for the landmark pipeline. Unlike
  /// the CNN pipeline's model, which has an explicit "nothing" output class,
  /// the landmark classifier was trained on only 28 classes (A-Z + del +
  /// space) with no "nothing" class, so the absence of a detected hand
  /// stands in for it instead. Only call the landmark classifier
  /// (landmark_tflite_service.dart) when this returns non-null.
  ///
  /// Declared `async` for interface parity with the CNN pipeline's
  /// Future-returning calls (see recognition_router.dart), even though
  /// [HandLandmarkerPlugin.detect] itself resolves synchronously.
  ///
  /// Deliberately does *not* mirror or otherwise flip coordinates relative
  /// to display state or detected handedness — landmarks are normalized
  /// (see [_normalize]) and classified exactly as MediaPipe reports them.
  /// An earlier session added a display-mirror flip plus a
  /// handedness-based canonicalization flip to fix a reported A/O, N/M,
  /// P/H, U/R mismatch, but that combination made "del" consistently
  /// misclassify as "N" at 95-100% confidence — removed for that reason.
  Future<List<double>?> extractLandmarks(
    CameraImage image,
    int sensorOrientation,
  ) async {
    final plugin = _plugin;
    if (plugin == null) return null;
    final hands = plugin.detect(image, sensorOrientation);
    if (hands.isEmpty) {
      _lastLandmarks = null;
      _lastHandedness = 'Unknown';
      return null;
    }
    _lastLandmarks = hands.first.landmarks;
    _lastHandedness = hands.first.handedness;
    return _normalize(hands.first.landmarks);
  }

  /// Flattens 21 (x, y, z) landmarks into a 63-float vector, subtracting the
  /// wrist landmark's (index 0) x/y/z from every point — the raw landmark
  /// coordinates as MediaPipe extracted them, no flip applied.
  List<double> _normalize(List<Landmark> landmarks) {
    final wrist = landmarks[0];
    final out = List<double>.filled(landmarkCount * 3, 0.0);
    for (var i = 0; i < landmarks.length; i++) {
      final lm = landmarks[i];
      out[i * 3] = lm.x - wrist.x;
      out[i * 3 + 1] = lm.y - wrist.y;
      out[i * 3 + 2] = lm.z - wrist.z;
    }
    if (kDebugMode) {
      // Diagnostic (see conversation, "Rank 2"): compare these ranges
      // against training data's expected ~-0.1..0.1 wrist-relative z. Values
      // wildly outside that range, or an inverted sign relative to what
      // training expected, would point at a z-convention mismatch between
      // mp.solutions.hands (legacy Python API, used to build the training
      // set) and this plugin's com.google.mediapipe.tasks...HandLandmarker
      // (new Tasks API, used here). Remove once Rank 2 is confirmed/ruled
      // out — this isn't meant to be permanent logging.
      debugPrint(
        '[LANDMARK-Z] wrist.z=${wrist.z.toStringAsFixed(4)} | '
        'thumbTip raw=${landmarks[4].z.toStringAsFixed(4)} '
        'rel=${out[4 * 3 + 2].toStringAsFixed(4)} | '
        'indexTip raw=${landmarks[8].z.toStringAsFixed(4)} '
        'rel=${out[8 * 3 + 2].toStringAsFixed(4)} | '
        'middleTip raw=${landmarks[12].z.toStringAsFixed(4)} '
        'rel=${out[12 * 3 + 2].toStringAsFixed(4)}',
      );
    }
    return out;
  }

  void dispose() {
    _plugin?.dispose();
    _plugin = null;
    _lastLandmarks = null;
  }
}
