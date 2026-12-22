import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/task_actions.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/task_access.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_form_sheet.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_reason_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

enum _TaskAction { edit, cancel, delete }

/// The "⋯" of a task's card for the reviewers: edit and cancel (while the task is open) and
/// delete. Not while the branch's subscription is paused: then the button says why.
class TaskMoreButton extends ConsumerWidget {
  const TaskMoreButton({super.key, required this.task});

  final StaffTask task;

  /// Whether the signed-in person gets the button at all.
  static bool visibleFor(WidgetRef ref) =>
      isTaskReviewer(ref.watch(currentRoleProvider));

  /// Tasks being deleted: the menu stays shut until the server answers.
  static final _deleting = <int>{};

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (_deleting.contains(task.id)) return;
    final l10n = context.l10n;
    if (ref.read(isReadOnlyProvider)) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    final open = !task.status.isClosed;
    final action = await showAppMenu<_TaskAction>(
      context,
      items: [
        if (open)
          AppMenuItem(
            value: _TaskAction.edit,
            label: l10n.tasksEditTitle,
            icon: LucideIcons.pencil,
          ),
        if (open)
          AppMenuItem(
            value: _TaskAction.cancel,
            label: l10n.tasksCancel,
            icon: LucideIcons.ban,
            danger: true,
          ),
        AppMenuItem(
          value: _TaskAction.delete,
          label: l10n.tasksDelete,
          icon: LucideIcons.trash2,
          danger: true,
        ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _TaskAction.edit:
        await TaskFormSheet.edit(context, task);
      case _TaskAction.cancel:
        await TaskReasonSheet.show(
          context,
          taskId: task.id,
          kind: TaskReasonKind.cancel,
        );
      case _TaskAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.tasksDeleteConfirm,
      message: l10n.tasksDeleteMessage(task.title),
      confirmLabel: l10n.tasksDelete,
      danger: true,
    );
    if (!confirmed || !context.mounted || !_deleting.add(task.id)) return;
    try {
      await ref.read(taskActionsProvider).delete(task.id);
      messenger.showSuccess(l10n.tasksDeleted, event: ToastEvent.removed);
      if (context.mounted && navigator.canPop()) navigator.pop();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.tasksActionError),
      );
    } finally {
      _deleting.remove(task.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.screenH),
      child: Builder(
        // The menu hangs from the button itself, so it needs the button's own context.
        builder: (buttonContext) => AppIconButton(
          icon: LucideIcons.ellipsis,
          tooltip: context.l10n.tasksMoreActions,
          onPressed: () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}
