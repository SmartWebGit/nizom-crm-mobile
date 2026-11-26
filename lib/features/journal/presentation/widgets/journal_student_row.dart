import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';

/// One student of the lesson as a row card of the kit (DESIGN.md, "Журнал · день"): the short name
/// (`Шарипов Р.`) with the status under it in the status color and the grade as a small badge, and
/// on the right the four attendance keys (present, late, absent, excused) — one tap sets the
/// status. In the "Grades" mode of the summary the right side is the grade tile instead. An absent
/// student's row is the "problem" row. A tap on the name (or on the grade) opens the student sheet
/// (status, grade, bonus, comment).
///
/// With `onAttendanceChanged` / `onGradeTap` `null` the row only shows (read-only lesson); a
/// student without a cell shows a note instead of the keys.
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

  static String _number(num value) =>
      value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final status = attendance;
    return AppTile.custom(
      state: status == AttendanceStatus.absent
          ? TileState.problem
          : TileState.normal,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: onGradeTap != null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onGradeTap,
                child: _NameAndStatus(row: this),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          if (student.hasEntry && mode == JournalRowMode.grades)
            GradeTile(grade: grade, bonus: bonus, onTap: onGradeTap)
          else if (student.hasEntry)
            StatusKeyRow(value: status, onChanged: onAttendanceChanged)
          else
            Text(
              context.l10n.journalNoEntry,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// Left part of the row: name (with the comment bubble) and, under it, the status and the grade.
class _NameAndStatus extends StatelessWidget {
  const _NameAndStatus({required this.row});

  final JournalStudentRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final status = row.attendance;
    final problem = status == AttendanceStatus.absent;

    final statusColor = status == null
        ? scheme.onSurfaceVariant
        : colors.soft(status.tone).foreground;
    final grade = row.grade;
    final bonus = row.bonus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                formatShortName(row.student.studentName),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: problem ? colors.errorText : scheme.onSurface,
                ),
              ),
            ),
            if (row.hasComment) ...[
              const SizedBox(width: AppSpacing.s1),
              Icon(
                Icons.chat_bubble_outline,
                size: 14,
                color: scheme.onSurfaceVariant,
                semanticLabel: l10n.journalEntryComment,
              ),
            ],
          ],
        ),
        if (row.student.hasEntry) ...[
          const SizedBox(height: AppSpacing.s1 / 2),
          Wrap(
            spacing: AppSpacing.s1h,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                status == null ? l10n.journalNotMarked : status.label(l10n),
                style: theme.textTheme.bodySmall?.copyWith(color: statusColor),
              ),
              if (grade != null)
                StatusBadge(
                  label: bonus != null && bonus > 0
                      ? '${JournalStudentRow._number(grade)} +${JournalStudentRow._number(bonus)}'
                      : JournalStudentRow._number(grade),
                  tone: AppTone.info,
                ),
            ],
          ),
        ],
      ],
    );
  }
}
