import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// A person's month in numbers: worked days out of planned and, for an employee, hours.
class TimesheetSummaryCard extends StatelessWidget {
  const TimesheetSummaryCard({super.key, required this.person});

  final TimesheetPerson person;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    Widget cell(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
    return AppCard(
      child: Row(
        children: [
          cell(
            l10n.timesheetSummaryDays,
            l10n.timesheetSummaryOf(
              '${person.workedDays}',
              '${person.plannedDays}',
            ),
          ),
          if (!person.isMentor)
            cell(
              l10n.timesheetSummaryHours,
              l10n.timesheetSummaryOf(
                _hours(person.workedHours),
                _hours(person.plannedHours),
              ),
            ),
        ],
      ),
    );
  }

  /// `8` for 8.0 and `7.5` for 7.5.
  static String _hours(num value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';
}
