import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_step.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_step_button.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_view_switch.dart';

/// The row under the app bar of the day (DESIGN.md, "Журнал · день"): `‹ 23 Nov` — "Day / Month"
/// — `27 Nov ›`. The side buttons step to the lesson before and after. At the edge of a month (or a
/// lesson block) they step into the next one with lessons, labelled with that month or day, and open
/// its first or last lesson. Leaving a lesson with unsaved changes asks first.
class JournalDayNav extends ConsumerWidget {
  const JournalDayNav({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(journalActivePeriodProvider(groupId)).value;
    final periods = ref.watch(journalPeriodsProvider(groupId)).value;
    final lessons = period == null
        ? null
        : ref
              .watch(journalLessonsProvider((groupId: groupId, period: period)))
              .value;
    final active = ref.watch(journalActiveLessonProvider(groupId)).value;

    final switcher = JournalViewSwitch(groupId: groupId);
    if (period == null ||
        periods == null ||
        lessons == null ||
        active == null) {
      return switcher;
    }

    final periodIndex = periods.indexOf(period);
    final index = lessons.indexWhere((lesson) => lesson.id == active.id);

    final JournalDayStep? previous = index > 0
        ? JournalDayStep.lesson(lessons[index - 1])
        : periodIndex > 0
        ? JournalDayStep.period(periods[periodIndex - 1], last: true)
        : null;
    final JournalDayStep? next = index >= 0 && index < lessons.length - 1
        ? JournalDayStep.lesson(lessons[index + 1])
        : periodIndex >= 0 && periodIndex < periods.length - 1
        ? JournalDayStep.period(periods[periodIndex + 1], last: false)
        : null;

    return Row(
      children: [
        JournalDayStepButton(groupId: groupId, step: previous, forward: false),
        const SizedBox(width: AppSpacing.s2),
        Expanded(child: switcher),
        const SizedBox(width: AppSpacing.s2),
        JournalDayStepButton(groupId: groupId, step: next, forward: true),
      ],
    );
  }
}
