import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_tile.dart';

/// Right part of the row in the grades mode: the stepper for a student who is at the lesson, else
/// why there is no grade. A reader sees the grade as a tile; a [viewer] (a student) sees no grade
/// as a plain dash, not an empty tile that looks like a field to fill in.
class JournalStudentGradeSide extends StatelessWidget {
  const JournalStudentGradeSide({
    super.key,
    required this.student,
    required this.attendance,
    required this.grade,
    required this.bonus,
    required this.maxGrade,
    required this.onGradeChanged,
    required this.onGradeTap,
    this.future = false,
    this.viewer = false,
  });

  final JournalStudentEntry student;
  final AttendanceStatus? attendance;
  final double? grade;
  final double? bonus;
  final int maxGrade;
  final ValueChanged<double>? onGradeChanged;
  final VoidCallback? onGradeTap;
  final bool future;
  final bool viewer;

  /// Room for two short lines of the reason.
  static const double _reasonWidth = 140;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final attendance = this.attendance;
    final change = onGradeChanged;

    final String? reason = future
        ? l10n.journalGradeFutureShort
        : change == null
        ? null
        : switch (attendance) {
            null => l10n.journalGradeNeedsAttendance,
            AttendanceStatus.absent => l10n.journalGradeAbsentShort,
            AttendanceStatus.present ||
            AttendanceStatus.late ||
            AttendanceStatus.excused => null,
          };

    if (reason != null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: _reasonWidth,
          minHeight: GradeStepper.height,
        ),
        child: Align(
          alignment: Alignment.centerRight,
          widthFactor: 1,
          child: Text(
            reason,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    if (change == null && viewer && grade == null) {
      return SizedBox(
        width: GradeTile.width,
        height: GradeTile.height,
        child: Center(
          child: Text(
            '—',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    if (change == null) {
      return GradeTile(grade: grade, bonus: bonus, onTap: onGradeTap);
    }

    return GradeStepper(
      value: grade,
      max: maxGrade,
      step: maxGrade > 10 ? 5 : 1,
      onChanged: change,
      onRejected: () =>
          ScaffoldMessenger.of(context)
              .showWarning(l10n.journalGradeOutOfRange(maxGrade)),
      semanticLabel: l10n.journalGradeInput(student.studentName),
      decreaseLabel: l10n.stepperDecrease,
      increaseLabel: l10n.stepperIncrease,
    );
  }
}
