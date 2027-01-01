import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_status_badge.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_student_grade_side.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_student_name_status.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_state_fade.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key_row.dart';

/// One student of the lesson as a row card of the kit (DESIGN.md, "Журнал · день"): the short name
/// (`Шарипов Р.`) with the status under it in the status color and the grade as a small badge, and
/// on the right the four attendance keys (present, late, absent, excused) — one tap sets the
/// status. In the "Grades" mode of the summary the right side is the grade tile instead. An absent
/// student's row is the "problem" row. A tap on the name (or on the grade) opens the student sheet
/// (status, grade, bonus, comment).
///
/// With `onAttendanceChanged` / `onGradeTap` `null` the row only shows (read-only lesson); a
/// student without a cell shows a note instead of the keys.
///
/// [viewer]: the person only reads the journal (a student). The keys, which look pressable, give
/// way to one status badge; [own] picks out the person's own row.
class JournalStudentRow extends StatelessWidget {
  const JournalStudentRow({
    super.key,
    required this.student,
    required this.attendance,
    required this.grade,
    required this.bonus,
    required this.onAttendanceChanged,
    required this.onGradeTap,
    this.hasComment = false,
    this.mode = JournalRowMode.attendance,
    this.maxGrade = 10,
    this.onGradeChanged,
    this.future = false,
    this.viewer = false,
    this.own = false,
    this.name,
  });

  final JournalStudentEntry student;

  /// What to show: the unsaved value if there is one, else the saved one.
  final AttendanceStatus? attendance;
  final double? grade;
  final double? bonus;
  final ValueChanged<AttendanceStatus>? onAttendanceChanged;
  final VoidCallback? onGradeTap;

  /// A small speech bubble after the name: the cell has a comment (it opens with the sheet).
  final bool hasComment;

  /// What the right side shows: the attendance keys or the grade.
  final JournalRowMode mode;

  /// The top of the scale of this lesson: 10, or 100 at an exam.
  final int maxGrade;

  /// Typed or stepped in the grades mode; `null`: the grade is only shown.
  final ValueChanged<double>? onGradeChanged;

  /// A lesson still to come: the keys are dimmed.
  final bool future;

  /// The person only reads the journal: a status badge instead of the keys.
  final bool viewer;

  /// The row of the person who looks (a student's own row): the "selected" row.
  final bool own;

  /// The name to show; `null`: the short form (see [JournalStudentNameStatus.name]).
  final String? name;

  static const double _dimmed = 0.4;

  @override
  Widget build(BuildContext context) {
    final status = attendance;
    // A mentor sees absences at a glance; a student sees their own row, not the class's absences.
    final state = own
        ? TileState.selected
        : !viewer && status == AttendanceStatus.absent
        ? TileState.problem
        : TileState.normal;
    return AppTile.custom(
      state: state,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: onGradeTap != null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onGradeTap,
                child: JournalStudentNameStatus(
                  student: student,
                  attendance: attendance,
                  grade: grade,
                  bonus: bonus,
                  hasComment: hasComment,
                  mode: mode,
                  showStatus: !viewer || mode == JournalRowMode.grades,
                  markAbsence: !viewer,
                  name: name,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          AppStateFade(
            state: (student.hasEntry, mode, viewer),
            alignment: AlignmentDirectional.centerEnd,
            child: switch ((student.hasEntry, mode, viewer)) {
              (true, JournalRowMode.grades, _) => JournalStudentGradeSide(
                student: student,
                attendance: attendance,
                grade: grade,
                bonus: bonus,
                maxGrade: maxGrade,
                onGradeChanged: onGradeChanged,
                onGradeTap: onGradeTap,
                future: future,
                viewer: viewer,
              ),
              (true, _, true) => JournalStatusBadge(status: status),
              (true, _, false) =>
                future
                    ? Opacity(
                        opacity: _dimmed,
                        child: StatusKeyRow(
                          value: status,
                          onChanged: onAttendanceChanged,
                        ),
                      )
                    : StatusKeyRow(
                        value: status,
                        onChanged: onAttendanceChanged,
                      ),
              _ => Text(
                context.l10n.journalNoEntry,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}
