import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_lesson_history_row.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_empty_card.dart';

/// The lessons of the month that have taken place, the newest first: the date, the attendance as an
/// icon and a word, the comment of the cell and the grade.
class StudentLessonHistory extends StatelessWidget {
  const StudentLessonHistory({
    super.key,
    required this.grid,
    required this.studentId,
  });

  /// `null`: a month without lessons.
  final JournalMonthGrid? grid;
  final int studentId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = grid;
    JournalGridStudent? student;
    for (final row in data?.students ?? const <JournalGridStudent>[]) {
      if (row.studentId == studentId) student = row;
    }
    final lessons = [
      for (final lesson in data?.lessons ?? const <JournalLesson>[])
        if (lesson.date != null &&
            !lesson.isInFuture &&
            student?.cells[lesson.id] != null)
          lesson,
    ]..sort((a, b) => b.date!.compareTo(a.date!));

    if (lessons.isEmpty) {
      return BlockEmptyCard(
        message: l10n.journalNoLessons,
        icon: LucideIcons.calendarX,
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, lesson) in lessons.indexed) ...[
            if (index > 0)
              Divider(
                height: AppSizes.border,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            StudentLessonHistoryRow(
              lesson: lesson,
              cell: student!.cells[lesson.id]!,
            ),
          ],
        ],
      ),
    );
  }
}
