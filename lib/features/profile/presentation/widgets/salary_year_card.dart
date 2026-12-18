import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_rolling_text.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// Green card with an edge: "Выплачено за 2026 · 19 660 TJS" and "Месяцев 6" on the right.
class SalaryYearCard extends StatelessWidget {
  const SalaryYearCard({
    super.key,
    required this.year,
    required this.paid,
    required this.months,
  });

  final int year;
  final num paid;
  final int months;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final onFace = colors.onSuccess;

    return EdgePressable(
      onTap: null,
      face: colors.successFill,
      edge: colors.successEdge,
      borderRadius: AppRadius.lgBorder,
      edgeHeight: 4,
      semanticsButton: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.salaryPaidForYear('$year'),
                    style: textTheme.bodySmall?.copyWith(
                      color: onFace,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: AppRollingText(
                      formatTjs(paid),
                      style: textTheme.headlineMedium?.copyWith(color: onFace),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.salaryMonthsLabel,
                  style: textTheme.bodySmall?.copyWith(
                    color: onFace,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AppRollingText(
                  '$months',
                  alignment: Alignment.centerRight,
                  style: textTheme.headlineSmall?.copyWith(color: onFace),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
