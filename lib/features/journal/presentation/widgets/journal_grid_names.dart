import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_former_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_label_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_metrics.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_row.dart';

/// The column of the month table that stays in place: the "Student" caption, one name per row and,
/// under "No longer in the group — 2", those who have left it.
class JournalGridNames extends StatelessWidget {
  const JournalGridNames({
    super.key,
    required this.grid,
    required this.headerHeight,
    required this.rowHeight,
    this.ownId,
  });

  final JournalMonthGrid grid;
  final double headerHeight;
  final double rowHeight;

  /// The person's own row (a student), tinted; `null`: none.
  final int? ownId;

  @override
  Widget build(BuildContext context) {
    final former = grid.formerStudents;
    return Column(
      children: [
        JournalGridRow(
          height: headerHeight,
          child: JournalGridLabelCell(
            text: context.l10n.journalColStudent,
            width: JournalGridMetrics.nameWidth,
            kind: JournalGridLabelKind.caption,
          ),
        ),
        for (final student in grid.currentStudents)
          JournalGridRow(
            height: rowHeight,
            own: ownId != null && student.studentId == ownId,
            child: JournalGridLabelCell(
              text: student.name,
              studentId: student.studentId,
              width: JournalGridMetrics.nameWidth,
              kind: JournalGridLabelKind.name,
            ),
          ),
        if (former.isNotEmpty)
          JournalGridRow(
            height: rowHeight,
            divider: true,
            child: JournalGridLabelCell(
              text: context.l10n.journalFormerTitle(former.length),
              width: JournalGridMetrics.nameWidth,
              kind: JournalGridLabelKind.note,
            ),
          ),
        for (final student in former)
          JournalGridRow(
            height: rowHeight,
            own: ownId != null && student.studentId == ownId,
            child: JournalGridFormerCell(student: student),
          ),
      ],
    );
  }
}
