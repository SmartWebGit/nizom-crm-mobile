import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/task_access.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_attachments_block.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_badges.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_comments_block.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_facts_card.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_history_block.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_more_button.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_status_actions.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// A task's card: the title and badges, who does it and by when, what to do and what to get, the
/// buttons for the person's turn, the comments and the history. "⋯" (reviewers) edits, cancels and
/// deletes.
class TaskScreen extends ConsumerWidget {
  const TaskScreen({super.key, required this.taskId});

  final int taskId;

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(taskCommentsProvider(taskId))
      ..invalidate(taskAttachmentsProvider(taskId))
      ..invalidate(taskHistoryProvider(taskId));
    try {
      final _ = await ref.refresh(taskDetailProvider(taskId).future);
    } on Object {
      // The screen shows the error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (taskId <= 0) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          leadingWidth: AppBackButton.width,
          title: Text(l10n.tasksCardTitle),
        ),
        body: EmptyState(message: l10n.errorNotFound),
      );
    }
    final theme = Theme.of(context);
    const sectionGap = SizedBox(height: AppSpacing.s4);
    const gap = SizedBox(height: AppSpacing.s2);
    final detail = ref.watch(taskDetailProvider(taskId));
    final loaded = detail.value;
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.tasksCardTitle),
        actions: [
          if (loaded != null && TaskMoreButton.visibleFor(ref))
            TaskMoreButton(task: loaded),
        ],
      ),
      body: AsyncValueView<StaffTask>(
        // After an action the card reloads behind the old values, not behind a skeleton.
        value: loaded == null ? detail : AsyncData(loaded),
        onRetry: () => ref.invalidate(taskDetailProvider(taskId)),
        loading: ListView(
          padding: context.screenPadding,
          children: const [
            ProfileBlockSkeleton(lines: 2),
            SizedBox(height: AppSpacing.s4),
            ProfileBlockSkeleton(lines: 3),
          ],
        ),
        data: (task) {
          final canWrite =
              isTaskReviewer(user?.role) ||
              (task.assigneeId != null &&
                  task.assigneeId == int.tryParse(user?.id ?? ''));
          final reason = task.cancelReason;
          return AppRefresh(
            onRefresh: () => _refresh(ref),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: context.screenPadding,
              children: [
                Text(task.title, style: theme.textTheme.headlineSmall),
                gap,
                TaskBadges(task: task),
                if (reason != null) ...[
                  gap,
                  AppErrorPlate(message: '${l10n.tasksCancelReason}: $reason'),
                ],
                sectionGap,
                TaskFactsCard(task: task),
                if (task.description != null) ...[
                  sectionGap,
                  SectionDivider(label: l10n.tasksSectionDescription),
                  gap,
                  Text(task.description!, style: theme.textTheme.bodyMedium),
                ],
                if (task.expectedResult != null) ...[
                  sectionGap,
                  SectionDivider(label: l10n.tasksSectionExpected),
                  gap,
                  Text(task.expectedResult!, style: theme.textTheme.bodyMedium),
                ],
                sectionGap,
                TaskStatusActions(task: task),
                sectionGap,
                TaskAttachmentsBlock(
                  taskId: task.id,
                  canWrite: canWrite && !task.status.isClosed,
                ),
                sectionGap,
                TaskCommentsBlock(taskId: task.id, canWrite: canWrite),
                sectionGap,
                TaskHistoryBlock(taskId: task.id),
              ],
            ),
          );
        },
      ),
    );
  }
}
