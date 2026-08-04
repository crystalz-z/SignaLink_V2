import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:tflite_flutter/tflite_flutter.dart';

/// Result of a single ASL alphabet inference.
class TFLiteRecognitionResult {
  final String letter;
  final double confidence; // 0.0 - 1.0

  const TFLiteRecognitionResult({
    required this.letter,
    required this.confidence,
  });
}

/// Loads the quantized MobileNetV2 ASL classifier.
///
/// The model's input tensor is uint8 [1, 224, 224, 3] with quantization
/// scale ~1/255 and zero-point 0, so a raw 0-255 RGB pixel buffer can be
/// copied straight into the tensor with no extra normalization. The output
/// tensor is uint8 [1, 29] (26 letters + "del"/"nothing"/"space" control
/// classes from the training set) and is dequantized via the tensor's own
/// scale/zero-point rather than a hardcoded constant, so this keeps working
/// if the model is retrained/requantized differently.
///
/// Actual inference runs in a background isolate (see
/// frame_inference_isolate.dart) rather than through this class directly —
/// [interpreterAddress] lets that isolate reattach to the same native
/// interpreter, since isolates share process memory.
class TFLiteService {
  static const modelAsset = 'assets/model/signalink_model_int8.tflite';
  static const labelsAsset = 'assets/model/class_indices.json';
  static const inputSize = 224;

  Interpreter? _interpreter;
  List<String>? _labels;
  double _outputScale = 1.0;
  int _outputZeroPoint = 0;

  bool get isReady => _interpreter != null && _labels != null;

  int get interpreterAddress => _interpreter!.address;
  List<String> get labels => _labels!;
  double get outputScale => _outputScale;
  int get outputZeroPoint => _outputZeroPoint;

  Future<void> load() async {
    final interpreter = await Interpreter.fromAsset(modelAsset);
    final outputParams = interpreter.getOutputTensor(0).params;
    _outputScale = outputParams.scale == 0 ? 1.0 : outputParams.scale;
    _outputZeroPoint = outputParams.zeroPoint;

    final raw = await rootBundle.loadString(labelsAsset);
    final classIndices = json.decode(raw) as Map<String, dynamic>;
    final labels = List<String>.filled(classIndices.length, '');
    classIndices.forEach((label, index) {
      labels[(index as num).toInt()] = label;
    });

    _interpreter = interpreter;
    _labels = labels;
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _labels = null;
  }
}
