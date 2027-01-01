import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/month_weeks.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/timesheet_day_look.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_day_key.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_legend.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_weekdays.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The month of one person day by day, with a legend: the row of the web's timesheet folded into a
/// calendar. A tap on a day opens its mark.
class TimesheetCalendar extends StatelessWidget {
  const TimesheetCalendar({
    super.key,
    required this.month,
    required this.person,
    required this.onDay,
  });

  final TimesheetMonth month;
  final TimesheetPerson person;

  /// `null`: the days are only shown.
  final ValueChanged<TimesheetDay>? onDay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onDay = this.onDay;
    final days = {for (final day in person.days) day.date.day: day};
    final looks = {
      for (final MapEntry(key: number, value: day) in days.entries)
        number: TimesheetDayLook.of(l10n, person, day),
    };

    Widget cell(DateTime? date) {
      if (date == null) return const SizedBox.shrink();
      final day = days[date.day];
      return TimesheetDayKey(
        date: date,
        look: looks[date.day],
        isToday: isDushanbeToday(date),
        onTap: onDay == null || day == null ? null : () => onDay(day),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppCalendarWeekdays(),
          const SizedBox(height: AppSpacing.s1),
          for (final week in monthWeeks(
            DateTime(month.year, month.month),
            firstDayOfWeek: MaterialLocalizations.of(context)
                .firstDayOfWeekIndex,
          ))
            Row(
              children: [
                for (final date in week)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s1 / 2),
                      child: cell(date),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: AppSpacing.s3),
          TimesheetLegend(
            looks: {
              for (final look in looks.values)
                look.label: look.label == l10n.timesheetKindHours
                    ? TimesheetDayLook(
                        label: look.label,
                        tone: look.tone,
                        solid: look.solid,
                        icon: LucideIcons.clock,
                      )
                    : look,
            }.values.toList(),
          ),
        ],
      ),
    );
  }
}
