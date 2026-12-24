import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/task_actions.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// Why a reviewer sends a task back, or cancels it. The server wants a few words for both.
enum TaskReasonKind { sendBack, cancel }

/// A sheet with one text field: what to fix (send back) or why the task is dropped (cancel).
class TaskReasonSheet extends ConsumerStatefulWidget {
  const TaskReasonSheet({super.key, required this.taskId, required this.kind});

  final int taskId;
  final TaskReasonKind kind;

  static Future<void> show(
    BuildContext context, {
    required int taskId,
    required TaskReasonKind kind,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => TaskReasonSheet(taskId: taskId, kind: kind),
  );

  @override
  ConsumerState<TaskReasonSheet> createState() => _TaskReasonSheetState();
}

class _TaskReasonSheetState extends ConsumerState<TaskReasonSheet>
    with SheetSubmit<TaskReasonSheet> {
  final _formKey = GlobalKey<FormState>();
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(taskActionsProvider);
    final text = _text.text.trim();
    final kind = widget.kind;
    await submitAndClose(() async {
      if (kind == TaskReasonKind.sendBack) {
        await actions.sendBack(widget.taskId, text);
        messenger.showSuccess(l10n.tasksReturned, event: ToastEvent.removed);
      } else {
        await actions.cancel(widget.taskId, text);
        messenger.showSuccess(l10n.tasksCancelled, event: ToastEvent.removed);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final sendBack = widget.kind == TaskReasonKind.sendBack;
    final error = submitError;

    return UnsavedSheetGuard(
      values: () => [_text.text],
      isBusy: submitting,
      child: AppSheetFrame(
        title: sendBack ? l10n.tasksReturnTitle : l10n.tasksCancelTitle,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _text,
                label: sendBack ? l10n.tasksReturnHint : l10n.tasksCancelHint,
                enabled: !submitting && !isReadOnly,
                minLines: 3,
                maxLines: 6,
                onChanged: (_) => clearSubmitError(),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? l10n.tasksReasonMissing
                    : null,
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.s3),
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.tasksActionError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: l10n.tasksReasonSubmit,
                variant: sendBack
                    ? AppButtonVariant.primary
                    : AppButtonVariant.danger,
                loading: submitting,
                locked: isReadOnly,
                onPressed: submitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
