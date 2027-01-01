import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_calendar.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_day_tile.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_mark_sheet.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_schedule_card.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_schedule_sheet.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_summary_card.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_unmarked_notice.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// One person's month: the numbers, the calendar and, for an employee, the schedule, the button
/// that marks a range of days and the marks with their comments. A mentor's days come from the
/// journal and are only shown.
class TimesheetPersonBody extends ConsumerWidget {
  const TimesheetPersonBody({
    super.key,
    required this.month,
    required this.person,
  });

  final TimesheetMonth month;
  final TimesheetPerson person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final locked = month.isConfirmed || person.isPayrollLocked;
    const gap = SizedBox(height: AppSpacing.s2);
    const sectionGap = SizedBox(height: AppSpacing.s4);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final hint = person.isMentor
        ? l10n.timesheetMentorHint
        : month.isConfirmed
        ? l10n.timesheetConfirmedLockHint
        : person.isPayrollLocked
        ? l10n.timesheetLockedHint
        : null;

    void mark([TimesheetDay? day]) => TimesheetMarkSheet.show(
      context,
      person: person,
      year: month.year,
      month: month.month,
      day: day,
    );
    final onDay = person.isMentor || locked || isReadOnly ? null : mark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TimesheetSummaryCard(person: person),
        if (hint != null) ...[gap, Text(hint, style: muted)],
        if (person.unmarkedDays > 0) ...[
          sectionGap,
          TimesheetUnmarkedNotice(month: month, person: person),
        ],
        if (!person.isMentor) ...[
          sectionGap,
          TimesheetScheduleCard(
            person: person,
            // A schedule from a later month is allowed in a checked month: the server refuses (409)
            // only for an approved salary.
            onEdit: isReadOnly || person.isPayrollLocked
                ? null
                : () => TimesheetScheduleSheet.show(context, person),
          ),
          sectionGap,
          AppButton(
            label: l10n.timesheetMarkAction,
            icon: LucideIcons.calendarCheck,
            locked: isReadOnly,
            onPressed: locked ? null : mark,
          ),
        ],
        sectionGap,
        SectionDivider(label: formatMonthYear(l10n, month.month, month.year)),
        gap,
        if (person.isMentor && person.days.isEmpty)
          Text(l10n.timesheetDaysMentorEmpty, style: muted)
        else ...[
          if (onDay != null) ...[
            Text(l10n.timesheetCalendarHint, style: muted),
            gap,
          ],
          TimesheetCalendar(month: month, person: person, onDay: onDay),
        ],
        if (person.marks case final marks when marks.isNotEmpty) ...[
          sectionGap,
          SectionDivider(label: l10n.timesheetDaysTitle),
          gap,
          for (final day in marks) ...[
            TimesheetDayTile(
              day: day,
              onTap: onDay == null ? null : () => onDay(day),
            ),
            gap,
          ],
        ],
      ],
    );
  }
}
