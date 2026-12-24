import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/timesheet_day_look.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_day_sign.dart';

/// What the signs of the calendar above mean (the web's `TimesheetLegend`). Only the ones that are
/// on it, so a quiet month does not explain nine signs.
class TimesheetLegend extends StatelessWidget {
  const TimesheetLegend({super.key, required this.looks});

  /// The looks to explain, each once.
  final List<TimesheetDayLook> looks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    return Wrap(
      spacing: AppSpacing.s3,
      runSpacing: AppSpacing.s1h,
      children: [
        for (final look in looks)
          if (look.plate(colors) case final plate?)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: plate.background,
                    borderRadius: AppRadius.smBorder,
                  ),
                  child: SizedBox.square(
                    dimension: AppSpacing.s4h,
                    child: Center(
                      child: TimesheetDaySign(
                        look: look,
                        color: plate.foreground,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s1h),
                Flexible(
                  child: Text(
                    look.label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
      ],
    );
  }
}
