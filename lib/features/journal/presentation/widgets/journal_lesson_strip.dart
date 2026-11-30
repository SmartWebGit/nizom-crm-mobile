import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';

import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_discard_guard.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_list.dart';

/// The days of the chosen month. Draws nothing until they are known; a failed load is shown by
/// the day below, once. [onPicked] runs after another lesson was chosen (the "Pick a lesson"
/// sheet closes then).
class JournalLessonStrip extends ConsumerWidget {
  const JournalLessonStrip({super.key, required this.groupId, this.onPicked});

  final int groupId;
  final VoidCallback? onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(journalActiveMonthProvider(groupId)).valueOrNull;
    if (month == null) return const SizedBox.shrink();

    final lessons = ref
        .watch(journalLessonsProvider((groupId: groupId, month: month)))
        .valueOrNull;
    if (lessons == null || lessons.isEmpty) return const SizedBox.shrink();

    final selectedId = ref
        .watch(journalActiveLessonProvider(groupId))
        .valueOrNull
        ?.id;

    return JournalLessonList(
      key: ValueKey(month),
      lessons: lessons,
      selectedId: selectedId,
      onSelect: (lessonId) async {
        if (lessonId == selectedId) return;
        if (!await confirmDiscardJournalChanges(context, ref, groupId)) return;
        ref.read(journalNavProvider(groupId).notifier).selectLesson(lessonId);
        onPicked?.call();
      },
    );
  }
}
