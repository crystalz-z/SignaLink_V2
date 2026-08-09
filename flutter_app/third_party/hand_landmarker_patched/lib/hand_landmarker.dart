import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:jni/jni.dart';

// This is the auto-generated file from jnigen.
import 'hand_landmarker_bindings.dart';

// --- Public Data Models ---
/// A detected hand with its landmarks.
class Hand {
  /// A list of 21 landmarks for the detected hand.
  final List<Landmark> landmarks;

  /// MediaPipe's raw handedness label ("Left"/"Right"), or "Unknown" if
  /// unavailable. See MyHandLandmarker.kt's doc comment: MediaPipe assumes
  /// a mirrored/selfie-style input by convention, but this plugin feeds it
  /// raw, un-mirrored frames, so this label isn't guaranteed to match true
  /// anatomical handedness — treat it as an opaque, consistent-per-session
  /// signal for normalizing which hand orientation was seen, not as a
  /// literal Left/Right fact.
  final String handedness;

  Hand(this.landmarks, {this.handedness = 'Unknown'});
}

/// A single landmark point with its 3D coordinates.
class Landmark {
  final double x;
  final double y;
  final double z;

  Landmark(this.x, this.y, this.z);
}

enum HandLandmarkerDelegate { cpu, gpu }

/// The main class for the Hand Landmarker plugin.
class HandLandmarkerPlugin {
  /// The underlying JNI-generated landmarker object.
  final MyHandLandmarker _landmarker;

  /// Private constructor to force initialization via the `create` method.
  HandLandmarkerPlugin._(this._landmarker);

  /// Creates and initializes the Hand Landmarker.
  static HandLandmarkerPlugin create({
    int numHands = 2,
    double minHandDetectionConfidence = 0.5,
    HandLandmarkerDelegate delegate = HandLandmarkerDelegate.gpu,
  }) {
    // Create the native MyHandLandmarker object.
    final contextObj = Jni.androidApplicationContext;

    final landmarker = MyHandLandmarker(contextObj);

    // Initialize the native landmarker with the provided options.
    landmarker.initialize(
      numHands,
      minHandDetectionConfidence,
      delegate == HandLandmarkerDelegate.gpu,
    );

    return HandLandmarkerPlugin._(landmarker);
  }

  /// Detects hand landmarks in a given [CameraImage].
  List<Hand> detect(CameraImage image, int sensorOrientation) {
    // Get the Y, U, and V planes from the CameraImage.
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    // Create JNI-compatible ByteBuffers for each plane.
    final yBuffer = JByteBuffer.fromList(yPlane.bytes);
    final uBuffer = JByteBuffer.fromList(uPlane.bytes);
    final vBuffer = JByteBuffer.fromList(vPlane.bytes);

    // Call the new native method with all the required plane data.
    final resultJString = _landmarker.detectFromYuv(
      yBuffer,
      uBuffer,
      vBuffer,
      image.width,
      image.height,
      yPlane.bytesPerRow,
      uPlane.bytesPerRow,
      uPlane.bytesPerPixel!,
      sensorOrientation,
    );
    final resultString = resultJString.toDartString();

    // Release native resources as soon as possible.
    yBuffer.release();
    uBuffer.release();
    vBuffer.release();
    resultJString.release();

    if (resultString.isEmpty || resultString == "[]") {
      return [];
    }

    // Parse the JSON result and map it to our clean data models. Each hand
    // is an object — {"landmarks": [...], "handedness": "Left"|"Right"} —
    // see MyHandLandmarker.kt's doc comment on why handedness travels
    // alongside the points now instead of a bare landmark array per hand.
    final parsedResult = jsonDecode(resultString) as List<dynamic>;
    final hands = parsedResult.map((handData) {
      final handMap = handData as Map<String, dynamic>;
      final landmarks = (handMap['landmarks'] as List<dynamic>).map((
        landmarkData,
      ) {
        final data = landmarkData as Map<String, dynamic>;
        return Landmark(data['x']!, data['y']!, data['z']!);
      }).toList();
      return Hand(
        landmarks,
        handedness: handMap['handedness'] as String? ?? 'Unknown',
      );
    }).toList();

    return hands;
  }

  /// Releases the native landmarker resources.
  void dispose() {
    _landmarker.release();
  }
}
