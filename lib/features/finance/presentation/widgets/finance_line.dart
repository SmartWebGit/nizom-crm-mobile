import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_rolling_text.dart';

/// One figure of a report: its name on the left, the value on the right; [strong] for a total.
class FinanceLine extends StatelessWidget {
  const FinanceLine({
    super.key,
    required this.label,
    required this.value,
    this.strong = false,
    this.color,
  });

  final String label;
  final String value;
  final bool strong;

  /// The value's tone (income green, a loss red); `null` is the usual text color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: strong ? null : theme.colorScheme.onSurfaceVariant,
                fontWeight: strong ? FontWeight.w700 : null,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          AppRollingText(
            value,
            alignment: Alignment.centerRight,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
