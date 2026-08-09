import 'package:flutter/material.dart';
import '../core/theme/app_status_colors.dart';

/// Color-coded confidence bar used on Recognition, Recognition Success,
/// and History — green for high confidence, amber for medium, red for low.
class ConfidenceBar extends StatelessWidget {
  final double confidence; // 0.0 - 1.0
  final double height;
  final bool showLabel;

  const ConfidenceBar({
    super.key,
    required this.confidence,
    this.height = 8,
    this.showLabel = true,
  });

  static Color colorFor(BuildContext context, double confidence) {
    final status = context.statusColors;
    if (confidence >= 0.85) return status.success;
    if (confidence >= 0.6) return status.warning;
    return status.error;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = ConfidenceBar.colorFor(context, confidence);
    final percent = (confidence * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'Confidence',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 42),
                child: Text(
                  '$percent%',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium?.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: LinearProgressIndicator(
            value: confidence.clamp(0, 1),
            minHeight: height,
            backgroundColor: theme.dividerColor,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
