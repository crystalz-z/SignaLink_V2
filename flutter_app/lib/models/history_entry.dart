/// A single logged recognition result, shown on the History screen. May
/// hold a single letter (from the old single-shot recognition flow) or a
/// whole spelled word (saved from the Recognition screen's Current Word) —
/// [letter] just means "what was recognized", not literally one character.
class HistoryEntry {
  final String letter;
  final double confidence; // 0.0 - 1.0
  final DateTime timestamp;

  const HistoryEntry({
    required this.letter,
    required this.confidence,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'letter': letter,
    'confidence': confidence,
    'timestamp': timestamp.millisecondsSinceEpoch,
  };

  factory HistoryEntry.fromMap(Map<String, dynamic> map) => HistoryEntry(
    letter: map['letter'] as String,
    confidence: (map['confidence'] as num).toDouble(),
    timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
  );
}
