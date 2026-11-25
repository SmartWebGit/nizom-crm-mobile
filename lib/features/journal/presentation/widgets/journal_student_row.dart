import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/shared/widgets/attendance_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// One student of the lesson: name, attendance chip, grade tile. A tap on the chip moves to the
/// next status, a tap on the tile opens the cell sheet. With `onAttendanceTap` / `onGradeTap`
/// `null` the row only shows (read-only lesson), and a student without a cell shows a note.
///
/// The name is the short one (`Sharipov R.`), as in the design frame; the full name is in the
/// title of the cell sheet. On a narrow screen the initials avatar is dropped, so the name gets
/// the room instead of being cut to a few letters.
class JournalStudentRow extends StatelessWidget {
  const JournalStudentRow({
    super.key,
    required this.student,
    required this.attendance,
    required this.grade,
    required this.bonus,
    required this.onAttendanceTap,
    required this.onGradeTap,
    this.hasComment = false,
  });

  final JournalStudentEntry student;

  /// What to show: the unsaved value if there is one, else the saved one.
  final AttendanceStatus? attendance;
  final double? grade;
  final double? bonus;
  final VoidCallback? onAttendanceTap;
  final VoidCallback? onGradeTap;

  /// A small speech bubble after the name: the cell has a comment (it opens with the grade tile).
  final bool hasComment;

  /// Column widths shared with the header above the rows (`JournalColumnsHeader`).
  static const double avatarRadius = 20;
  static const double avatarSlot = avatarRadius * 2 + AppSpacing.s3;
  static const double attendanceWidth = 112;
  static const double gradeWidth = GradeTile.width;

  /// Below this row width (a 360 dp phone has 328) the avatar is not drawn. With it the name
  /// column would be under 100 dp.
  static const double _avatarMinRowWidth = 352;

  /// The header asks the same question, so its captions stay over their columns.
  static bool showsAvatar(double rowWidth) => rowWidth >= _avatarMinRowWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.rowTall),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              if (showsAvatar(constraints.maxWidth)) ...[
                UserAvatar(name: student.studentName, radius: avatarRadius),
                const SizedBox(width: AppSpacing.s3),
              ],
              Expanded(child: _name(context, theme)),
              const SizedBox(width: AppSpacing.s2),
              SizedBox(width: attendanceWidth, child: _attendance(context)),
              const SizedBox(width: AppSpacing.s3),
              SizedBox(width: gradeWidth, child: _grade()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _name(BuildContext context, ThemeData theme) {
    final name = Text(
      formatShortName(student.studentName),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall,
    );
    if (!hasComment) return name;

    return Row(
      children: [
        Flexible(child: name),
        const SizedBox(width: AppSpacing.s1),
        Icon(
          Icons.chat_bubble_outline,
          size: 16,
          color: theme.colorScheme.onSurfaceVariant,
          semanticLabel: context.l10n.journalEntryComment,
        ),
      ],
    );
  }

  Widget _attendance(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    if (!student.hasEntry) {
      return Text(
        l10n.journalNoEntry,
        textAlign: TextAlign.center,
        style: muted,
      );
    }
    // A mark that cannot be set (read-only lesson) is "Not marked", not an invitation to "Mark".
    if (attendance == null && onAttendanceTap == null) {
      return Text(
        l10n.journalNotMarked,
        textAlign: TextAlign.center,
        style: muted,
      );
    }
    return AttendanceChip(
      status: attendance,
      width: attendanceWidth,
      onTap: onAttendanceTap,
    );
  }

  Widget _grade() {
    if (!student.hasEntry) return const SizedBox.shrink();
    return GradeTile(grade: grade, bonus: bonus, onTap: onGradeTap);
  }
}
