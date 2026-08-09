import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/captured_frame.dart';

/// Snapshots captured during live Recognition, newest first — shown as the
/// horizontally scrollable gallery on the Recognition screen.
class CapturedFramesNotifier extends Notifier<List<CapturedFrame>> {
  @override
  List<CapturedFrame> build() => [];

  void add({
    required String letter,
    required double confidence,
    required Uint8List imageBytes,
  }) {
    state = [
      CapturedFrame(
        letter: letter,
        confidence: confidence,
        imageBytes: imageBytes,
        timestamp: DateTime.now(),
      ),
      ...state,
    ];
  }

  /// Removes a single captured frame immediately — identity-based (no
  /// equality override on [CapturedFrame]), matching how it's referenced
  /// from the strip's delete icon (the exact instance being displayed).
  void remove(CapturedFrame frame) {
    state = state.where((f) => !identical(f, frame)).toList();
  }

  void clear() {
    state = [];
  }
}

final capturedFramesProvider =
    NotifierProvider<CapturedFramesNotifier, List<CapturedFrame>>(
      CapturedFramesNotifier.new,
    );
