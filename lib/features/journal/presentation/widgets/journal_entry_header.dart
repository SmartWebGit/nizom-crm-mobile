import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_audit_line.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_type_badge.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';

/// Top of the cell sheet: the student (avatar and name), which lesson it is and its type, "×", and
/// who marked the cell last.
class JournalEntryHeader extends StatelessWidget {
  const JournalEntryHeader({
    super.key,
    required this.studentName,
    required this.studentId,
    required this.type,
    this.subtitle,
    this.audit,
    this.onHistory,
  });

  final String studentName;

  /// Picks the color of the avatar. Never shown.
  final int studentId;
  final LessonType type;

  /// Under the name: which lesson this is.
  final String? subtitle;
  final AuditStamp? audit;

  /// Makes the line "who marked it last" a link to all changes of the cell.
  final VoidCallback? onHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = this.subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InitialsAvatar(name: studentName, id: studentId),
            const SizedBox(width: AppSpacing.s2h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    studentName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: AppSpacing.s1h,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      JournalTypeBadge(type: type),
                    ],
                  ),
                ],
              ),
            ),
            AppIconButton(
              icon: LucideIcons.x,
              tooltip: context.l10n.actionClose,
              variant: AppIconButtonVariant.secondary,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
        JournalAuditLine(audit: audit, onHistory: onHistory),
      ],
    );
  }
}
