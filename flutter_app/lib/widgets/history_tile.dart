import 'package:flutter/material.dart';
import '../models/history_entry.dart';

/// One row in the History list — recognized text and a relative timestamp
/// (e.g. "2m ago", "Yesterday"). No confidence bar — that's still recorded
/// on [HistoryEntry] (used elsewhere, e.g. saving a Current Sentence),
/// just not shown here.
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
    final isWord = entry.letter.length > 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            isWord ? Icons.short_text_rounded : Icons.text_fields_rounded,
            color: theme.colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              entry.letter,
              softWrap: true,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(_relativeTime(entry.timestamp), style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
