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
    this.hint,
  });

  final String label;
  final String value;
  final bool strong;

  /// The value's tone (income green, a loss red); `null` is the usual text color.
  final Color? color;

  /// Small print under the name: how the figure came to be ("worked 20 of 26 days").
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: strong ? null : theme.colorScheme.onSurfaceVariant,
                      fontWeight: strong ? FontWeight.w700 : null,
                    ),
                  ),
                  if (hint case final hint?)
                    Text(
                      hint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth.isFinite
                    ? constraints.maxWidth * 0.5
                    : double.infinity,
              ),
              child: AppRollingText(
                value,
                alignment: Alignment.centerRight,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
