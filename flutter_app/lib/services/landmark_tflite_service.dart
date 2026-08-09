import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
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

    // Per-class accuracy can't be verified without seeing what the model
    // was actually choosing *between* — a bare top-1 confidence doesn't
    // say whether e.g. "del" at 60% means "clearly del but the model is
    // unsure" or "del and S are neck-and-neck". Logging the full top-3
    // here (every classify() call, so it covers whichever class is
    // currently being held up to the camera) is the cheapest way to get
    // that signal for real, live-tested evaluation data instead of
    // guessing at it.
    if (kDebugMode) {
      _logTop3(outputView, classCount, labels);
    }

    return LandmarkRecognitionResult(
      letter: letter,
      confidence: bestValue.clamp(0.0, 1.0),
    );
  }

  void _logTop3(ByteData outputView, int classCount, List<String> labels) {
    final ranked = List<int>.generate(classCount, (i) => i)
      ..sort(
        (a, b) => outputView
            .getFloat32(b * 4, Endian.little)
            .compareTo(outputView.getFloat32(a * 4, Endian.little)),
      );
    final top3 = ranked.take(3).map((i) {
      final label = i < labels.length ? labels[i] : '?';
      final value = outputView.getFloat32(i * 4, Endian.little);
      return '$label=${(value * 100).toStringAsFixed(1)}%';
    }).join(' | ');
    debugPrint('[TOP3] $top3');

    // TEMP-DIAGNOSTIC: report only, no fix — the full distribution shape
    // (one confident spike vs flat/noisy across many classes) tells us
    // whether the input format itself is wrong even when landmarks are
    // individually well-formed, which top-3 alone can hide.
    final full = ranked.map((i) {
      final label = i < labels.length ? labels[i] : '?';
      final value = outputView.getFloat32(i * 4, Endian.little);
      return '$label=${(value * 100).toStringAsFixed(1)}';
    }).join(',');
    debugPrint('[FULL28] $full');
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _labels = null;
  }
}
