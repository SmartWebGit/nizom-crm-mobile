import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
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

/// Sends the cancel with the person's [reason] and the form's [idempotencyKey]. Returns the
/// reversal row's `amount` when the server sends it.
typedef ReverseSubmit = Future<num?> Function({
  required String reason,
  required String idempotencyKey,
});

/// "Cancel the operation" of a student's wallet (`POST /api/StudentAccounts/antigravity`): the
/// reason (5 characters or more, the manager sees it) and a red button. The money goes back with a
/// line of the opposite sign; it is done once and cannot be undone.
class ReverseOperationSheet extends ConsumerStatefulWidget {
  const ReverseOperationSheet({
    super.key,
    required this.operation,
    required this.onSubmit,
    this.isCharge = false,
  });

  /// What is cancelled, in words: the kind and the sum.
  final String operation;
  final ReverseSubmit onSubmit;

  /// True for a monthly tuition charge: a discount change after payment can alter what returns.
  final bool isCharge;

  static const int minReasonLength = 5;
  static const int maxReasonLength = 500;

  /// `true` once the operation is cancelled.
  static Future<bool> show(
    BuildContext context, {
    required String operation,
    required ReverseSubmit onSubmit,
    bool isCharge = false,
  }) async {
    final done = await showAppSheet<bool>(
      context,
      guarded: true,
      builder: (_) => ReverseOperationSheet(
        operation: operation,
        onSubmit: onSubmit,
        isCharge: isCharge,
      ),
    );
    return done ?? false;
  }

  @override
  ConsumerState<ReverseOperationSheet> createState() =>
      _ReverseOperationSheetState();
}

class _ReverseOperationSheetState extends ConsumerState<ReverseOperationSheet>
    with SheetSubmit<ReverseOperationSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();
  String? _idempotencyKey;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _formChanged() {
    _idempotencyKey = null;
    clearSubmitError();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final key = _idempotencyKey ??= createIdempotencyKey();
    await submitAndClose(() async {
      try {
        final returned = await widget.onSubmit(
          reason: _reason.text.trim(),
          idempotencyKey: key,
        );
        final message = widget.isCharge && returned != null
            ? l10n.reverseDoneReturned(formatTjs(returned.abs()))
            : l10n.reverseDone;
        messenger.showSuccess(message, event: ToastEvent.removed);
      } on ApiException catch (error) {
        if (error.code == idempotencyKeyReusedCode) _idempotencyKey = null;
        rethrow;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    final enabled = !submitting && !isReadOnly;

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [_reason.text.trim()],
      child: AppSheetFrame(
        title: l10n.reverseTitle,
        subtitle: widget.operation,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.isCharge ? l10n.reverseHintCharge : l10n.reverseHint,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppTextField(
                controller: _reason,
                label: l10n.reverseReasonLabel,
                hint: l10n.reverseReasonHint,
                enabled: enabled,
                maxLines: 2,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    ReverseOperationSheet.maxReasonLength,
                  ),
                ],
                onChanged: (_) => _formChanged(),
                validator: (value) =>
                    (value ?? '').trim().length <
                        ReverseOperationSheet.minReasonLength
                    ? l10n.reasonTooShort(ReverseOperationSheet.minReasonLength)
                    : null,
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.s3),
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.reverseError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: l10n.reverseSubmit,
                variant: AppButtonVariant.danger,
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
