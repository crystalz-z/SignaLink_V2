import 'dart:typed_data';

/// A snapshot of the camera frame at the moment a distinct ASL letter was
/// recognized, so the user can review what the model actually saw.
class CapturedFrame {
  final String letter;
  final double confidence; // 0.0 - 1.0
  final Uint8List imageBytes; // JPEG-encoded thumbnail
  final DateTime timestamp;

  const CapturedFrame({
    required this.letter,
    required this.confidence,
    required this.imageBytes,
    required this.timestamp,
  });
}
