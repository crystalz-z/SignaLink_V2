import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:tflite_flutter/tflite_flutter.dart';

/// Result of a single landmark-based ASL classification.
class LandmarkRecognitionResult {
  final String letter;
  final double confidence; // 0.0 - 1.0

  const LandmarkRecognitionResult({
    required this.letter,
    required this.confidence,
  });
}

/// Loads the ASL classifier trained on MediaPipe hand landmarks rather than
/// raw pixels.
///
/// The model's input tensor is float32 [1, 63] — 21 hand landmarks × x/y/z,
/// wrist-normalized (see mediapipe_service.dart) — unlike the CNN pipeline's
/// uint8 [1, 224, 224, 3] image tensor. The output tensor is float32 [1, 28]
/// softmax (A-Z + "del" + "space"; no "nothing" class — see
/// mediapipe_service.dart for why). tflite_flutter's `Tensor.data` always
/// hands back raw bytes regardless of tensor type, so the output is decoded
/// as little-endian float32 explicitly rather than read off `.data` the way
/// tflite_service.dart does for its already-uint8 output.
class LandmarkTFLiteService {
  static const modelAsset = 'assets/model/landmark_model.tflite';
  static const labelsAsset = 'assets/model/landmark_labels.json';
  static const inputLength = 63;

  Interpreter? _interpreter;
  List<String>? _labels;

  bool get isReady => _interpreter != null && _labels != null;

  Future<void> load() async {
    final interpreter = await Interpreter.fromAsset(modelAsset);

    final raw = await rootBundle.loadString(labelsAsset);
    final labelIndices = json.decode(raw) as Map<String, dynamic>;
    final labels = List<String>.filled(labelIndices.length, '');
    labelIndices.forEach((label, index) {
      labels[(index as num).toInt()] = label;
    });

    _interpreter = interpreter;
    _labels = labels;
  }

  /// Runs the classifier on a single 63-float wrist-normalized landmark
  /// vector (see [MediaPipeService.extractLandmarks]) and returns the
  /// top-scoring letter and its softmax confidence.
  ///
  /// Unlike the CNN pipeline, this doesn't run in a background isolate: the
  /// model is a tiny 63-in/28-out classifier with no image preprocessing or
  /// convolutions, so `invoke()` is sub-millisecond and running it inline on
  /// the calling isolate isn't a camera-preview jank risk the way the CNN
  /// pipeline's crop/resize/convolve is.
  LandmarkRecognitionResult classify(List<double> landmarks) {
    final interpreter = _interpreter!;
    final labels = _labels!;

    interpreter.getInputTensor(0).setTo(landmarks);
    interpreter.invoke();

    final outputBytes = interpreter.getOutputTensor(0).data;
    final outputView = ByteData.sublistView(outputBytes);
    final classCount = outputBytes.length ~/ 4;

    var bestIndex = 0;
    var bestValue = double.negativeInfinity;
    for (var i = 0; i < classCount; i++) {
      final value = outputView.getFloat32(i * 4, Endian.little);
      if (value > bestValue) {
        bestValue = value;
        bestIndex = i;
      }
    }
    final letter = bestIndex < labels.length ? labels[bestIndex] : '?';
    return LandmarkRecognitionResult(
      letter: letter,
      confidence: bestValue.clamp(0.0, 1.0),
    );
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _labels = null;
  }
}
