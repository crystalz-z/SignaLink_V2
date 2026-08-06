import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One character of the word being spelled out — a captured letter with its
/// confidence, or a space (confidence null; a space isn't a recognized sign,
/// so there's nothing to score).
class CurrentWordEntry {
  final String char;
  final double? confidence;

  const CurrentWordEntry(this.char, this.confidence);
}

class CurrentWordState {
  final List<CurrentWordEntry> entries;

  const CurrentWordState({this.entries = const []});

  String get text => entries.map((e) => e.char).join();

  bool get isEmpty => entries.isEmpty;

  /// Average confidence across the letters (not spaces) that make up the
  /// word so far — used as the word's overall confidence when saved to
  /// History. Null if the word has no scored letters yet (e.g. it's empty,
  /// or is only spaces).
  double? get averageConfidence {
    final scored = entries.map((e) => e.confidence).whereType<double>();
    if (scored.isEmpty) return null;
    return scored.reduce((a, b) => a + b) / scored.length;
  }
}

/// The word currently being spelled out letter-by-letter on the Recognition
/// screen, via the same sustained-confidence capture gate that drives the
/// "Captured Signs" thumbnail strip. Deliberately in-memory only (not
/// Hive-backed like history_provider.dart/settings_provider.dart) — this is
/// a scratch buffer for the word in progress, not something that needs to
/// survive an app restart; only explicitly *saved* words persist to
/// History.
class CurrentWordNotifier extends Notifier<CurrentWordState> {
  @override
  CurrentWordState build() => const CurrentWordState();

  void appendLetter(String letter, double confidence) {
    state = CurrentWordState(
      entries: [...state.entries, CurrentWordEntry(letter, confidence)],
    );
  }

  void appendSpace() {
    state = CurrentWordState(
      entries: [...state.entries, const CurrentWordEntry(' ', null)],
    );
  }

  /// Handles a "del" capture — removes the last character (letter or
  /// space), if any.
  void deleteLast() {
    if (state.entries.isEmpty) return;
    state = CurrentWordState(
      entries: state.entries.sublist(0, state.entries.length - 1),
    );
  }

  void clear() {
    state = const CurrentWordState();
  }
}

final currentWordProvider =
    NotifierProvider<CurrentWordNotifier, CurrentWordState>(
      CurrentWordNotifier.new,
    );
