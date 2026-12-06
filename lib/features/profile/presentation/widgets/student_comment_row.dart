import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';

/// A mentor's comment: the text, then the day, the group and the author's short name.
class StudentCommentRow extends StatelessWidget {
  const StudentCommentRow({super.key, required this.comment});

  final StudentJournalComment comment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shortAuthor = formatShortName(comment.commentAuthorName);
    final meta = [
      if (comment.entryDate != null) formatDate(comment.entryDate),
      if (comment.groupName.trim().isNotEmpty) comment.groupName.trim(),
      if (shortAuthor.isNotEmpty) shortAuthor,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sanitizeBackendText(comment.comment),
          style: theme.textTheme.bodyMedium,
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            meta,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
