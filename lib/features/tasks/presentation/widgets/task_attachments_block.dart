import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_attachment.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_attachment_add_button.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_attachment_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Files" of a task: what was attached, and "Add a file" for the reviewers and the assignee
/// ([canWrite]); anyone else only reads.
class TaskAttachmentsBlock extends ConsumerWidget {
  const TaskAttachmentsBlock({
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
        SectionDivider(label: l10n.tasksAttachments),
        const SizedBox(height: AppSpacing.s2),
        AsyncBlock<List<TaskAttachment>>(
          value: ref.watch(taskAttachmentsProvider(taskId)),
          onRetry: () => ref.invalidate(taskAttachmentsProvider(taskId)),
          isEmpty: (files) => files.isEmpty,
          emptyMessage: l10n.tasksAttachmentsEmpty,
          loading: const SkeletonTileList(avatar: false, itemCount: 1),
          data: (files) => Column(
            children: [
              for (final (i, file) in files.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.s1h),
                TaskAttachmentRow(
                  taskId: taskId,
                  attachment: file,
                  canDelete: canWrite,
                ),
              ],
            ],
          ),
        ),
        if (canWrite) ...[
          const SizedBox(height: AppSpacing.s3),
          TaskAttachmentAddButton(taskId: taskId),
        ],
      ],
    );
  }
}
