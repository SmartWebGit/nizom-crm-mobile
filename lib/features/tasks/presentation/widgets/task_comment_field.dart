import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/task_actions.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// The box under the comments: a line of text and a send key. Empty text is not sent; a second tap
/// while the first is on its way is dropped.
class TaskCommentField extends ConsumerStatefulWidget {
  const TaskCommentField({super.key, required this.taskId});

  final int taskId;

  @override
  ConsumerState<TaskCommentField> createState() => _TaskCommentFieldState();
}

class _TaskCommentFieldState extends ConsumerState<TaskCommentField> {
  final _text = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(taskActionsProvider);
    setState(() => _sending = true);
    try {
      await actions.addComment(widget.taskId, text);
      if (mounted) _text.clear();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.tasksCommentError),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enabled = !_sending && !ref.watch(isReadOnlyProvider);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: AppTextField(
            controller: _text,
            label: l10n.tasksCommentHint,
            labelAbove: false,
            enabled: enabled,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.newline,
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        AppIconButton(
          icon: LucideIcons.send,
          tooltip: l10n.tasksCommentSend,
          loading: _sending,
          onPressed: enabled ? _send : null,
        ),
      ],
    );
  }
}
