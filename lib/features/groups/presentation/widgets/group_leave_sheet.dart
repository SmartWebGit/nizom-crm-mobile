import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_member_actions.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "Left the group" with the reason: the student's future lessons leave the journal, the money
/// stays where it is. The student moves to the group's "Left" tab, from where they come back.
class GroupLeaveSheet extends ConsumerStatefulWidget {
  const GroupLeaveSheet({
    super.key,
    required this.groupId,
    required this.studentId,
    required this.studentName,
    this.send,
  });

  final int groupId;
  final int studentId;
  final String studentName;

  /// Sends the reason somewhere else than the ordinary group (a cluster group's student).
  final Future<void> Function(String reason)? send;

  static const reasonMax = 200;

  static Future<bool?> show(
    BuildContext context, {
    required int groupId,
    required int studentId,
    required String studentName,
    Future<void> Function(String reason)? send,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => GroupLeaveSheet(
      groupId: groupId,
      studentId: studentId,
      studentName: studentName,
      send: send,
    ),
  );

  @override
  ConsumerState<GroupLeaveSheet> createState() => _GroupLeaveSheetState();
}

class _GroupLeaveSheetState extends ConsumerState<GroupLeaveSheet>
    with SheetSubmit<GroupLeaveSheet> {
  final _reason = TextEditingController();
  bool _tried = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _reason.text.trim();
    if (reason.isEmpty) {
      setState(() => _tried = true);
      return invalidFormFeedback();
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(groupMemberActionsProvider);
    await submitAndClose(() async {
      final send = widget.send;
      if (send != null) {
        await send(reason);
      } else {
        await actions.leave(widget.groupId, widget.studentId, reason);
      }
      messenger.showSuccess(l10n.groupLeft, event: ToastEvent.removed);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    final missing = _tried && _reason.text.trim().isEmpty;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      values: () => [_reason.text],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.groupStudentLeave,
        subtitle: l10n.groupLeaveSubtitle(widget.studentName),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _reason,
              label: l10n.groupLeaveReason,
              hint: l10n.groupLeaveReasonHint,
              enabled: !submitting && !isReadOnly,
              hasError: missing,
              maxLines: 3,
              minLines: 2,
              inputFormatters: [
                LengthLimitingTextInputFormatter(GroupLeaveSheet.reasonMax),
              ],
              onChanged: (_) => clearSubmitError(),
            ),
            if (missing) ...[
              const SizedBox(height: AppSpacing.s1),
              Text(
                l10n.groupLeaveReasonMissing,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.groupLeaveError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.groupLeaveSubmit,
              variant: AppButtonVariant.danger,
              loading: submitting,
              locked: isReadOnly,
              onPressed: submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
