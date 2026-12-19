import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/task_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/task_actions.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/task_access.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_reason_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// The buttons under a task's card, by whose turn it is: the assignee takes a new or returned task
/// into work and hands in a task in work; a reviewer accepts or sends back a task handed in.
class TaskStatusActions extends ConsumerStatefulWidget {
  const TaskStatusActions({super.key, required this.task});

  final StaffTask task;

  @override
  ConsumerState<TaskStatusActions> createState() => _TaskStatusActionsState();
}

class _TaskStatusActionsState extends ConsumerState<TaskStatusActions> {
  /// One request at a time: a second tap while the first is on its way is dropped.
  bool _busy = false;

  Future<void> _run(
    Future<void> Function(TaskActions actions) request,
    String done,
  ) async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(taskActionsProvider);
    setState(() => _busy = true);
    try {
      await request(actions);
      messenger.showSuccess(done);
    } on Object catch (error) {
      // A refusal often means the card is stale (somebody else moved the task): read it again.
      ref.invalidate(taskDetailProvider(widget.task.id));
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.tasksActionError),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final task = widget.task;
    final user = ref.watch(currentUserProvider);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final isAssignee =
        task.assigneeId != null &&
        task.assigneeId == int.tryParse(user?.id ?? '');
    final isReviewer = isTaskReviewer(user?.role);
    final status = task.status;

    final buttons = <Widget>[
      if (isAssignee &&
          (status == TaskStatus.newTask || status == TaskStatus.returned))
        AppButton(
          label: l10n.tasksStart,
          loading: _busy,
          locked: isReadOnly,
          onPressed: _busy
              ? null
              : () => _run((a) => a.start(task.id), l10n.tasksStarted),
        ),
      if (isAssignee && status == TaskStatus.inProgress)
        AppButton(
          label: l10n.tasksSubmit,
          variant: AppButtonVariant.success,
          loading: _busy,
          locked: isReadOnly,
          onPressed: _busy
              ? null
              : () => _run((a) => a.submit(task.id), l10n.tasksSubmitted),
        ),
      if (isReviewer && status == TaskStatus.submitted) ...[
        AppButton(
          label: l10n.tasksApprove,
          variant: AppButtonVariant.success,
          loading: _busy,
          locked: isReadOnly,
          onPressed: _busy
              ? null
              : () => _run((a) => a.approve(task.id), l10n.tasksApproved),
        ),
        AppButton(
          label: l10n.tasksReturn,
          variant: AppButtonVariant.outline,
          locked: isReadOnly,
          onPressed: _busy
              ? null
              : () => TaskReasonSheet.show(
                  context,
                  taskId: task.id,
                  kind: TaskReasonKind.sendBack,
                ),
        ),
      ],
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, button) in buttons.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.s2),
          button,
        ],
      ],
    );
  }
}
