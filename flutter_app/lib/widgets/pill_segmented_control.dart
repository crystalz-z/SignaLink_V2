import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// A pill-shaped segmented control where every segment is wrapped in an
/// [Expanded], so each one keeps the same width regardless of whether the
/// active segment's checkmark icon is showing — a plain [Row] of
/// intrinsically-sized segments would shift width when that icon
/// appears/disappears, which was a real layout bug in an earlier version
/// of this screen.
class PillSegmentedControl<T> extends StatelessWidget {
  final List<T> values;
  final T selected;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onChanged;

  const PillSegmentedControl({
    super.key,
    required this.values,
    required this.selected,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 44,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (var i = 0; i < values.length; i++) ...[
            if (i > 0) Container(width: 1, height: 24, color: theme.dividerColor),
            Expanded(
              child: _Segment(
                label: labelBuilder(values[i]),
                active: values[i] == selected,
                onTap: () => onChanged(values[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Inactive text must come from the theme, not a hardcoded white — on a
    // light background that made this text invisible (a real bug the
    // light-theme pass caught).
    final inactiveColor = theme.textTheme.bodyLarge?.color ?? Colors.white;

    return InkWell(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.darkPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (active) ...[
              const Icon(Icons.check, size: 16, color: Colors.black),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.black : inactiveColor,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
