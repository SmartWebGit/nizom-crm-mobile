import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/attendance_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';

/// A cell as plain text, for someone who may not change it (a student, a lesson of another
/// mentor, a paused subscription): the attendance, the grade, the comment with its category, and
/// the button that closes the sheet.
class JournalEntryReadView extends StatelessWidget {
  const JournalEntryReadView({
    super.key,
    required this.attendance,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
  });

  final AttendanceStatus? attendance;
  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final text = comment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (attendance == null)
          Text(
            l10n.journalNotMarked,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          Row(
            children: [
              AttendanceChip(status: attendance, onTap: null),
              if (grade != null) ...[
                const SizedBox(width: AppSpacing.s3),
                GradeTile(grade: grade, bonus: bonusPoints, onTap: null),
              ],
            ],
          ),
        if (text != null) ...[
          const SizedBox(height: AppSpacing.s4),
          InfoItem(label: l10n.journalEntryComment, value: text),
          if (category != null) ...[
            const SizedBox(height: AppSpacing.s3),
            InfoItem(
              label: l10n.journalEntryCategory,
              value: category!.label(l10n),
            ),
          ],
        ],
        const SizedBox(height: AppSpacing.s4),
        SizedBox(
          width: double.infinity,
          child: AppButton(
            label: l10n.journalEntryClose,
            variant: AppButtonVariant.outline,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}
