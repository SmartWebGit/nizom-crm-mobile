import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_header_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_label_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_metrics.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_row.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_total_cell.dart';

/// What the screen does for one cell of the table.
typedef JournalCellLabel = String Function(
  JournalGridStudent student,
  JournalLesson lesson,
  JournalCell? cell,
);
typedef JournalCellTap = VoidCallback? Function(
  JournalGridStudent student,
  JournalLesson lesson,
  JournalCell? cell,
);

/// The part of the month table that scrolls sideways: a column per lesson (the date on top, a cell
/// per student) and the month's total at the end. The rows go as in `JournalGridNames`: the class, an
/// empty grey row, those who have left it.
class JournalGridColumns extends StatelessWidget {
  const JournalGridColumns({
    super.key,
    required this.grid,
    required this.layer,
    required this.headerHeight,
    required this.rowHeight,
    required this.tintOf,
    required this.labelOf,
    required this.tapOf,
    required this.onOpenLesson,
    this.viewer = false,
    this.ownId,
  });

  final JournalMonthGrid grid;
  final JournalRowMode layer;
  final double headerHeight;
  final double rowHeight;

  /// The background of a lesson's column (today, an exam), or `null`.
  final Color? Function(JournalLesson lesson) tintOf;

  /// What a screen reader says for a cell.
  final JournalCellLabel labelOf;

  /// What a tap on a cell does, or `null` when it does nothing.
  final JournalCellTap tapOf;

  /// A tap on a date: open that lesson as a day.
  final ValueChanged<int> onOpenLesson;

  /// The person only reads the journal (a student): no "not held" dots, no locks on lessons to
  /// come, no comment dots and no red attendance on a classmate's row.
  final bool viewer;

  /// The person's own row, tinted; `null`: none.
  final int? ownId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final grades = layer == JournalRowMode.grades;
    final former = grid.formerStudents;
    final width = grid.lessons.fold(
      JournalGridMetrics.totalWidth,
      (sum, lesson) => sum + JournalGridMetrics.lessonWidth(lesson.type),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JournalGridRow(
          height: headerHeight,
          child: Row(
            children: [
              for (final lesson in grid.lessons)
                JournalGridHeaderCell(
                  key: ValueKey(lesson.id),
                  lesson: lesson,
                  onTap: () => onOpenLesson(lesson.id),
                  showNotHeld: !viewer,
                ),
              JournalGridLabelCell(
                text: grades ? l10n.journalColSum : l10n.journalColAttendance,
                width: JournalGridMetrics.totalWidth,
                kind: JournalGridLabelKind.caption,
              ),
            ],
          ),
        ),
        for (final student in grid.currentStudents) _row(student, grades),
        if (former.isNotEmpty)
          JournalGridRow(
            height: rowHeight,
            divider: true,
            child: SizedBox(width: width),
          ),
        for (final student in former) _row(student, grades),
      ],
    );
  }

  Widget _row(JournalGridStudent student, bool grades) => JournalGridRow(
    height: rowHeight,
    own: ownId != null && student.studentId == ownId,
    child: Row(
      children: [
        for (final lesson in grid.lessons)
          JournalGridCell(
            key: ValueKey((student.studentId, lesson.id)),
            cell: student.cells[lesson.id],
            layer: layer,
            future: lesson.isInFuture,
            wide: lesson.type == LessonType.exam,
            tint: tintOf(lesson),
            showComment: !viewer || student.studentId == ownId,
            lockFuture: !viewer,
            semanticLabel: labelOf(student, lesson, student.cells[lesson.id]),
            onTap: tapOf(student, lesson, student.cells[lesson.id]),
          ),
        JournalGridTotalCell(
          student: student,
          grades: grades,
          // Nobody worries about the attendance of a student who has left.
          alert: !student.isFormer && (!viewer || student.studentId == ownId),
        ),
      ],
    ),
  );
}
