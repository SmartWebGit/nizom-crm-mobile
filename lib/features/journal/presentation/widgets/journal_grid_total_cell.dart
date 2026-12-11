import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_label_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_metrics.dart';

/// The last column of a student's row: the points of the month, or the attendance (red under 75 %).
class JournalGridTotalCell extends StatelessWidget {
  const JournalGridTotalCell({
    super.key,
    required this.student,
    required this.grades,
    this.alert = true,
  });

  final JournalGridStudent student;

  /// The table shows grades (the points) rather than attendance (the share).
  final bool grades;

  /// `false`: low attendance is not shown in red (a classmate's row in a student's journal).
  final bool alert;

  /// Attendance under this share is shown in red.
  static const int lowAttendance = 75;

  @override
  Widget build(BuildContext context) {
    final percent = student.attendancePercent;
    return JournalGridLabelCell(
      text: grades
          ? formatScore(student.totalPoints)
          : percent == null
          ? '—'
          : '$percent%',
      width: JournalGridMetrics.totalWidth,
      kind: JournalGridLabelKind.total,
      alert: alert && !grades && percent != null && percent < lowAttendance,
    );
  }
}
