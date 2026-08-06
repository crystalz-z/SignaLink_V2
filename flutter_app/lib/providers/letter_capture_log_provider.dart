import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/letter_capture.dart';

/// Durable log of every individual capture-gate lock-in — every letter,
/// "del", and "space" the Recognition screen ever sustained-held on,
/// independent of whether it ended up in a saved word or a captured-frame
/// thumbnail. Persisted to the 'letter_captures' Hive box (opened in
/// main.dart) so it survives app restarts; unlike
/// captured_frames_provider.dart's gallery, this never stores images (just
/// letter/confidence/timestamp), so it stays cheap to keep indefinitely.
class LetterCaptureLogNotifier extends Notifier<List<LetterCapture>> {
  Box get _box => Hive.box('letter_captures');

  @override
  List<LetterCapture> build() {
    return _box.values
        .map(
          (raw) => LetterCapture.fromMap(Map<String, dynamic>.from(raw as Map)),
        )
        .toList()
        .reversed
        .toList();
  }

  void log(String letter, double confidence) {
    final capture = LetterCapture(
      letter: letter,
      confidence: confidence,
      timestamp: DateTime.now(),
    );
    _box.add(capture.toMap());
    state = [capture, ...state];
  }
}

final letterCaptureLogProvider =
    NotifierProvider<LetterCaptureLogNotifier, List<LetterCapture>>(
      LetterCaptureLogNotifier.new,
    );
