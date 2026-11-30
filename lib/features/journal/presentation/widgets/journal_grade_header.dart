import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_type_badge.dart';

/// "Grade [Regular · 0–10]  ·  Picked: 8" over the grade keys of a sheet: the title and the scale
/// on the left, what is going on with the grade on the right (why it is off, or what is picked).
class JournalGradeHeader extends StatelessWidget {
  const JournalGradeHeader({
    super.key,
    required this.type,
    required this.attendance,
    required this.grade,
    this.showType = true,
  });

  final LessonType type;
  final AttendanceStatus? attendance;
  final double? grade;

  /// Off where the sheet already shows the type in its header.
  final bool showType;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final status = attendance;
    final value = grade;

    final blocked = status == null || status == AttendanceStatus.absent;
    final String hint;
    if (status == null) {
      final text = l10n.journalGradeNeedsAttendance;
      hint = text.substring(0, 1).toUpperCase() + text.substring(1);
    } else if (status == AttendanceStatus.absent) {
      hint = l10n.journalGradeAbsentNote;
    } else if (value == null || value <= 0) {
      hint = l10n.journalGradeNone;
    } else {
      hint = l10n.journalGradeSelected(formatScore(value));
    }

    return Row(
      children: [
        Text(
          type == LessonType.exam ? l10n.journalScoreTitle : l10n.gradeLabel,
          style: theme.textTheme.labelMedium,
        ),
        if (showType) ...[
          const SizedBox(width: AppSpacing.s1h),
          JournalTypeBadge(type: type),
        ],
        const SizedBox(width: AppSpacing.s2),
        Expanded(
          child: Text(
            hint,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodySmall?.copyWith(
              color: blocked
                  ? context.appColors.errorText
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
