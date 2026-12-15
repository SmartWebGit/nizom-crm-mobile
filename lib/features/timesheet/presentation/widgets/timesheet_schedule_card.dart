import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_hours.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

/// The employee's schedule: weekdays and hours a day, with a pencil to change it. Without one the
/// salary is paid in full, and the card warns about it.
class TimesheetScheduleCard extends StatelessWidget {
  const TimesheetScheduleCard({
    super.key,
    required this.person,
    required this.onEdit,
  });

  final TimesheetPerson person;

  /// `null` when the schedule cannot be changed now (checked month, approved salary).
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final days = [
      for (final day in Weekday.values)
        if (person.workDays.contains(day)) day.shortLabel(l10n),
    ].join(' ');
    final hours = person.hoursPerDay;
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.timesheetScheduleTitle,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.s1),
                if (person.hasSchedule && hours != null)
                  Text(
                    l10n.timesheetScheduleValue(days, formatHours(hours)),
                    style: theme.textTheme.bodyMedium,
                  )
                else
                  Text(
                    l10n.timesheetNoScheduleWarning,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
          AppIconButton(
            tooltip: l10n.timesheetScheduleEdit,
            icon: LucideIcons.pencil,
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}
