import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_comment.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';

/// One comment: who wrote it and when, then the text. A comment the server wrote itself (a status
/// change) is shown quieter and has no avatar.
class TaskCommentRow extends StatelessWidget {
  const TaskCommentRow({super.key, required this.comment});

  final TaskComment comment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final author = comment.authorName;
    final caption = [?author, formatDateTime(comment.createdAt)].join(' · ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!comment.isSystem && author != null) ...[
          InitialsAvatar(id: comment.id, name: author),
          const SizedBox(width: AppSpacing.s2),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                caption,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: AppSpacing.s1),
              Text(
                comment.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: comment.isSystem ? muted : null,
                  fontStyle: comment.isSystem ? FontStyle.italic : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
