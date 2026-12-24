import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_person_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// The employees or the mentors of the month, each opening their own calendar.
class TimesheetPeopleSection extends StatelessWidget {
  const TimesheetPeopleSection({
    super.key,
    required this.title,
    required this.people,
    this.hint,
  });

  final String title;

  /// A line under the title: where the days of these people come from.
  final String? hint;
  final List<TimesheetPerson> people;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gap = SizedBox(height: AppSpacing.s2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: title),
        gap,
        if (hint case final hint?) ...[
          Text(
            hint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          gap,
        ],
        for (final person in people) ...[
          TimesheetPersonTile(
            person: person,
            onTap: () => context.push(
              AppRoutes.timesheetPerson(mentor: person.isMentor, id: person.id),
            ),
          ),
          gap,
        ],
      ],
    );
  }
}
