import 'package:flutter/material.dart';

enum ChecklistStepStatus { pending, active, done }

/// One row of the animated 4-step checklist on the Loading AI screen.
class ChecklistStep extends StatelessWidget {
  final String label;
  final ChecklistStepStatus status;

  const ChecklistStep({super.key, required this.label, required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDone = status == ChecklistStepStatus.done;
    final isActive = status == ChecklistStepStatus.active;

    Widget leading;
    if (isDone) {
      leading = Icon(Icons.check_circle_rounded, color: colorScheme.primary, size: 22);
    } else if (isActive) {
      leading = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
        ),
      );
    } else {
      leading = Icon(
        Icons.radio_button_unchecked_rounded,
        color: theme.textTheme.bodyMedium?.color,
        size: 22,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 14),
          Text(
            label,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: isDone || isActive
                  ? theme.textTheme.bodyLarge?.color
                  : theme.textTheme.bodyMedium?.color,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
