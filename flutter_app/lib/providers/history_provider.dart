import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/history_entry.dart';
import 'auth_provider.dart';

/// Prefix separating one user's entries from another's within the shared
/// 'history' Hive box — e.g. key `<userId>:<timestamp>`. Hive preserves key
/// insertion order on iteration, so filtering by this prefix still yields
/// entries in chronological order.
String _keyPrefix(String userId) => '$userId:';

/// Logged recognition results, newest first, scoped to whichever user is
/// currently signed in (see auth_provider.dart) — populated whenever the
/// user taps "Save to History" on the Recognition screen's Current
/// Sentence card. Persisted to the 'history' Hive box (opened in
/// main.dart), so it survives app restarts and carries over across sign
/// out/back in for the same account.
class HistoryNotifier extends Notifier<List<HistoryEntry>> {
  Box get _box => Hive.box('history');

  @override
  List<HistoryEntry> build() {
    final userId = ref.watch(currentUserProvider);
    if (userId == null) return [];
    final prefix = _keyPrefix(userId);
    return _box.keys
        .where((k) => k.toString().startsWith(prefix))
        .map(
          (k) => HistoryEntry.fromMap(
            Map<String, dynamic>.from(_box.get(k) as Map),
          ),
        )
        .toList()
        .reversed
        .toList();
  }

  void add(String letter, double confidence) {
    final userId = ref.read(currentUserProvider);
    if (userId == null) return;
    final entry = HistoryEntry(
      letter: letter,
      confidence: confidence,
      timestamp: DateTime.now(),
    );
    final key = '${_keyPrefix(userId)}${entry.timestamp.microsecondsSinceEpoch}';
    _box.put(key, entry.toMap());
    state = [entry, ...state];
  }

  void clear() {
    final userId = ref.read(currentUserProvider);
    if (userId == null) return;
    final prefix = _keyPrefix(userId);
    final keys = _box.keys.where((k) => k.toString().startsWith(prefix));
    _box.deleteAll(keys);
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
