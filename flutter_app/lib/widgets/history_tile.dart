import 'package:flutter/material.dart';
import '../models/history_entry.dart';
import 'confidence_bar.dart';

/// One row in the History list — recognized letter, confidence bar, and
/// a relative timestamp (e.g. "2m ago", "Yesterday").
class HistoryTile extends StatelessWidget {
  final HistoryEntry entry;

  const HistoryTile({super.key, required this.entry});

  String _relativeTime(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = ConfidenceBar.colorFor(context, entry.confidence);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(
                  entry.letter,
                  maxLines: 1,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: color,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConfidenceBar(
                  confidence: entry.confidence,
                  height: 6,
                  showLabel: false,
                ),
                const SizedBox(height: 8),
                Text(
                  '${(entry.confidence * 100).round()}% confidence',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(_relativeTime(entry.timestamp), style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
