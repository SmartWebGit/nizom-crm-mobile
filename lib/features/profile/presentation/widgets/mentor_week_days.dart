import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_week.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/schedule_day_section.dart';

/// The days of a mentor's week: today first, then up to Sunday, and the passed ones at the end under
/// their own heading.
class MentorWeekDays extends StatelessWidget {
  const MentorWeekDays({
    super.key,
    required this.week,
    required this.onOpenGroup,
  });

  final MentorWeek week;
  final ValueChanged<int> onOpenGroup;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScheduleDaySection(
          day: week.today,
          today: true,
          onOpenGroup: onOpenGroup,
        ),
        for (final day in week.upcoming)
          ScheduleDaySection(day: day, onOpenGroup: onOpenGroup),
        if (week.past.isNotEmpty) ...[
          // A heading: a second divider right over the day's own would melt into it.
          Text(
            context.l10n.schedulePast,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s3),
          for (final day in week.past)
            ScheduleDaySection(day: day, onOpenGroup: onOpenGroup),
        ],
      ],
    );
  }
}
