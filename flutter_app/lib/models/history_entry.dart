/// A single logged recognition result, shown on the History screen.
class HistoryEntry {
  final String letter;
  final double confidence; // 0.0 - 1.0
  final DateTime timestamp;

  const HistoryEntry({
    required this.letter,
    required this.confidence,
    required this.timestamp,
  });
}
