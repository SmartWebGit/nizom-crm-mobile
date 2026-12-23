import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_pick.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// Whose lesson days are picked in the calendar: "Auto · 2", then each mentor of the team with how
/// many days they have. The next taps in the calendar go to the picked one.
class LessonMentorPills extends StatelessWidget {
  const LessonMentorPills({
    super.key,
    required this.mentors,
    required this.pick,
    required this.selected,
    required this.onSelected,
  });

  final List<GroupMentor> mentors;
  final LessonDatesPick pick;

  /// `null`: "auto".
  final int? selected;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppChoiceChips<int?>(
          label: l10n.clustersDatesMentorsTitle,
          value: selected,
          onChanged: onSelected,
          options: [
            AppSelectOption(
              value: null,
              label: '${l10n.clustersMentorAuto} · ${pick.countOf(null)}',
            ),
            for (final mentor in mentors)
              AppSelectOption(
                value: mentor.id,
                label: '${mentor.fullName} · ${pick.countOf(mentor.id)}',
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s1h),
        Text(
          l10n.clustersMentorAutoHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
