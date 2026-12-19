import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/task_actions.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/files/file_pick_message.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// "Add a file": opens the phone's files and sends the chosen one to the task at once. A second
/// tap while a file is on its way is dropped; a paused subscription locks the button.
class TaskAttachmentAddButton extends ConsumerStatefulWidget {
  const TaskAttachmentAddButton({super.key, required this.taskId});

  final int taskId;

  @override
  ConsumerState<TaskAttachmentAddButton> createState() =>
      _TaskAttachmentAddButtonState();
}

class _TaskAttachmentAddButtonState
    extends ConsumerState<TaskAttachmentAddButton> {
  bool _busy = false;

  Future<void> _add() async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(taskActionsProvider);
    final picker = ref.read(appFilePickerProvider);
    setState(() => _busy = true);
    try {
      final file = await picker.pick(
        extensions: AppFilePicker.documentExtensions,
        maxMegabytes: AppFilePicker.documentMaxMegabytes,
      );
      if (file == null) return;
      messenger.showInfo(l10n.tasksAttachmentUploading);
      await actions.addAttachment(widget.taskId, file.bytes, file.name);
      messenger.showSuccess(l10n.tasksAttachmentAdded);
    } on FilePickException catch (error) {
      messenger.showWarning(filePickMessage(l10n, error));
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.tasksAttachmentError),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: context.l10n.tasksAttachmentAdd,
      icon: LucideIcons.paperclip,
      variant: AppButtonVariant.outline,
      loading: _busy,
      locked: ref.watch(isReadOnlyProvider),
      onPressed: _busy ? null : _add,
    );
  }
}
