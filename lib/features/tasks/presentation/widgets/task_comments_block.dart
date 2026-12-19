import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_comment.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_comment_field.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_comment_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Comments" of a task: the talk between the reviewer and the assignee, and a box to add to it.
/// [canWrite] is for the reviewers and the assignee; anyone else only reads.
class TaskCommentsBlock extends ConsumerWidget {
  const TaskCommentsBlock({
    super.key,
    required this.taskId,
    required this.canWrite,
  });

  final int taskId;
  final bool canWrite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.tasksComments),
        const SizedBox(height: AppSpacing.s2),
        AsyncBlock<List<TaskComment>>(
          value: ref.watch(taskCommentsProvider(taskId)),
          onRetry: () => ref.invalidate(taskCommentsProvider(taskId)),
          isEmpty: (comments) => comments.isEmpty,
          emptyMessage: l10n.tasksCommentsEmpty,
          loading: const SkeletonTileList(avatar: false, itemCount: 2),
          data: (comments) => Column(
            children: [
              for (final (i, comment) in comments.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.s3),
                TaskCommentRow(comment: comment),
              ],
            ],
          ),
        ),
        if (canWrite) ...[
          const SizedBox(height: AppSpacing.s3),
          TaskCommentField(taskId: taskId),
        ],
      ],
    );
  }
}
