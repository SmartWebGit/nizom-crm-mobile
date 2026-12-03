import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_step.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_step_button.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_view_switch.dart';

/// The row under the app bar of the day (DESIGN.md, "Журнал · день"): `‹ 23 Nov` — "Day / Month"
/// — `27 Nov ›`. The side buttons step to the lesson before and after. At the edge of a month they
/// step into the next month with lessons (labelled with that month) and open its first or last
/// lesson. Leaving a lesson with unsaved changes asks first.
class JournalDayNav extends ConsumerWidget {
  const JournalDayNav({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(journalActiveMonthProvider(groupId)).valueOrNull;
    final months = ref.watch(journalMonthsProvider(groupId)).valueOrNull;
    final lessons = month == null
        ? null
        : ref
              .watch(journalLessonsProvider((groupId: groupId, month: month)))
              .valueOrNull;
    final active = ref.watch(journalActiveLessonProvider(groupId)).valueOrNull;

    final switcher = JournalViewSwitch(groupId: groupId);
    if (month == null || months == null || lessons == null || active == null) {
      return switcher;
    }

    final sorted = [...months]..sort();
    final monthIndex = sorted.indexOf(month);
    final index = lessons.indexWhere((lesson) => lesson.id == active.id);

    final JournalDayStep? previous = index > 0
        ? JournalDayStep.lesson(lessons[index - 1])
        : monthIndex > 0
        ? JournalDayStep.month(sorted[monthIndex - 1], last: true)
        : null;
    final JournalDayStep? next = index >= 0 && index < lessons.length - 1
        ? JournalDayStep.lesson(lessons[index + 1])
        : monthIndex >= 0 && monthIndex < sorted.length - 1
        ? JournalDayStep.month(sorted[monthIndex + 1], last: false)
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
