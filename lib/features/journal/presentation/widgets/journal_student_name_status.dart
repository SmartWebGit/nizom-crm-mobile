import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Left part of a student row: the short name (the full one when two share it) with a comment
/// mark, the status under it in the status color, and the grade (with the bonus) as a small badge.
class JournalStudentNameStatus extends StatelessWidget {
  const JournalStudentNameStatus({
    super.key,
    required this.student,
    required this.attendance,
    required this.grade,
    required this.bonus,
    this.hasComment = false,
    this.mode = JournalRowMode.attendance,
    this.showStatus = true,
    this.markAbsence = true,
    this.name,
  });

  final JournalStudentEntry student;
  final AttendanceStatus? attendance;
  final double? grade;
  final double? bonus;
  final bool hasComment;
  final JournalRowMode mode;

  /// `false` where the status already stands on the right as a badge (a student's journal).
  final bool showStatus;

  /// `false` in a student's journal: a classmate's absence is not singled out by a red name.
  final bool markAbsence;

  /// The name to show; `null`: the short form of the student's name. The day passes the full name
  /// when two students share the short one.
  final String? name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final status = attendance;
    final problem = markAbsence && status == AttendanceStatus.absent;

    final statusColor = status == null
        ? scheme.onSurfaceVariant
        : colors.soft(status.tone).foreground;
    final grade = this.grade;
    final bonus = this.bonus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                name ?? formatShortName(student.studentName),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: problem ? colors.errorText : scheme.onSurface,
                ),
              ),
            ),
            if (hasComment) ...[
              const SizedBox(width: AppSpacing.s1),
              Icon(
                LucideIcons.messageCircle,
                size: 14,
                color: scheme.onSurfaceVariant,
                semanticLabel: l10n.journalEntryComment,
              ),
            ],
          ],
        ),
        if (student.hasEntry &&
            (showStatus ||
                (grade != null && mode == JournalRowMode.attendance))) ...[
          const SizedBox(height: AppSpacing.s1 / 2),
          Wrap(
            spacing: AppSpacing.s1h,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (showStatus)
                Text(
                  status == null ? l10n.journalNotMarked : status.label(l10n),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: statusColor,
                  ),
                ),
              if (grade != null && mode == JournalRowMode.attendance)
                StatusBadge(
                  label: bonus != null && bonus > 0
                      ? '${formatScore(grade)} +${formatScore(bonus)}'
                      : formatScore(grade),
                  tone: AppTone.info,
                ),
            ],
          ),
        ],
      ],
    );
  }
}
