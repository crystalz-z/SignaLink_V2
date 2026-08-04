import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/history_entry.dart';

/// Logged recognition results, newest first. Populated whenever the user
/// taps "Save to History" on the Recognition Success screen.
class HistoryNotifier extends Notifier<List<HistoryEntry>> {
  @override
  List<HistoryEntry> build() => [];

  void add(String letter, double confidence) {
    state = [
      HistoryEntry(
        letter: letter,
        confidence: confidence,
        timestamp: DateTime.now(),
      ),
      ...state,
    ];
  }

  void clear() {
    state = [];
  }
}

final historyProvider = NotifierProvider<HistoryNotifier, List<HistoryEntry>>(
  HistoryNotifier.new,
);

/// Today's logged entries, newest first — the shared filter behind both
/// [todayCountProvider] and [todayAverageAccuracyProvider] so the two
/// numbers always describe the same window instead of silently drifting
/// out of sync (count scoped to today, accuracy scoped to all-time).
final _todayEntriesProvider = Provider<List<HistoryEntry>>((ref) {
  final history = ref.watch(historyProvider);
  final now = DateTime.now();
  return history
      .where(
        (e) =>
            e.timestamp.year == now.year &&
            e.timestamp.month == now.month &&
            e.timestamp.day == now.day,
      )
      .toList();
});

/// Number of recognitions logged today — feeds the Home "Today's Count"
/// stat card.
final todayCountProvider = Provider<int>((ref) {
  return ref.watch(_todayEntriesProvider).length;
});

/// Average confidence across today's logged recognitions — feeds the Home
/// "Avg. Accuracy" stat card, right next to Today's Count. Null when
/// nothing has been recognized yet today.
final todayAverageAccuracyProvider = Provider<double?>((ref) {
  final todayEntries = ref.watch(_todayEntriesProvider);
  if (todayEntries.isEmpty) return null;
  final total = todayEntries.fold<double>(0, (sum, e) => sum + e.confidence);
  return total / todayEntries.length;
});
