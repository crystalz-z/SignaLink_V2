/// A single sustained-hold capture-gate lock-in event — every individual
/// letter (or "del"/"space") the recognizer locked onto, regardless of
/// whether it ended up in a saved word. Distinct from [HistoryEntry], which
/// only covers explicitly-saved words/letters.
class LetterCapture {
  final String letter;
  final double confidence; // 0.0 - 1.0
  final DateTime timestamp;

  const LetterCapture({
    required this.letter,
    required this.confidence,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'letter': letter,
    'confidence': confidence,
    'timestamp': timestamp.millisecondsSinceEpoch,
  };

  factory LetterCapture.fromMap(Map<String, dynamic> map) => LetterCapture(
    letter: map['letter'] as String,
    confidence: (map['confidence'] as num).toDouble(),
    timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
  );
}
