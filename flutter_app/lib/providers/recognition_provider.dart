import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecognitionResult {
  final String letter;
  final double confidence; // 0.0 - 1.0

  const RecognitionResult({required this.letter, required this.confidence});
}

class RecognitionState {
  final RecognitionResult? result;
  final bool isPaused;
  final String? error;

  const RecognitionState({this.result, this.isPaused = false, this.error});

  RecognitionState copyWith({
    RecognitionResult? result,
    bool clearResult = false,
    bool? isPaused,
    String? error,
    bool clearError = false,
  }) {
    return RecognitionState(
      result: clearResult ? null : (result ?? this.result),
      isPaused: isPaused ?? this.isPaused,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Drives the Recognition screen's live prediction state. The screen itself
/// owns the CameraController + RecognitionService/TFLiteService (they're
/// tied to the screen's lifecycle, not app-wide state) and pushes each
/// inference result in here so the UI can stay reactive.
class RecognitionNotifier extends Notifier<RecognitionState> {
  @override
  RecognitionState build() => const RecognitionState();

  void setResult(String letter, double confidence) {
    if (state.isPaused) return;
    state = state.copyWith(
      result: RecognitionResult(letter: letter, confidence: confidence),
      clearError: true,
    );
  }

  void setError(String message) {
    state = state.copyWith(error: message);
  }

  void togglePause() {
    state = state.copyWith(isPaused: !state.isPaused);
  }

  void reset() {
    state = const RecognitionState();
  }
}

final recognitionProvider =
    NotifierProvider<RecognitionNotifier, RecognitionState>(
      RecognitionNotifier.new,
    );
