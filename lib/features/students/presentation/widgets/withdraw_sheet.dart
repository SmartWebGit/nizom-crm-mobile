import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/top_up_method.dart';
import 'package:nizom_crm_mobile/core/enums/top_up_method_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/students/domain/top_up_amount.dart';
import 'package:nizom_crm_mobile/features/students/presentation/amount_problem_message.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/student_wallet_actions.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/reverse_operation_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "Give money back" from a student's wallet (`POST /api/StudentAccounts/withdraw`): the sum (no
/// more than the balance), how it was given and why; the client sees the reason on the online
/// receipt. One `Idempotency-Key` per filled form.
class WithdrawSheet extends ConsumerStatefulWidget {
  const WithdrawSheet({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.accountCode,
    required this.balance,
  });

  final int studentId;
  final String studentName;
  final String accountCode;
  final num balance;

  static Future<bool> show(
    BuildContext context, {
    required int studentId,
    required String studentName,
    required String accountCode,
    required num balance,
  }) async {
    final done = await showAppSheet<bool>(
      context,
      guarded: true,
      builder: (_) => WithdrawSheet(
        studentId: studentId,
        studentName: studentName,
        accountCode: accountCode,
        balance: balance,
      ),
    );
    return done ?? false;
  }

  @override
  ConsumerState<WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends ConsumerState<WithdrawSheet>
    with SheetSubmit<WithdrawSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  TopUpMethod _method = TopUpMethod.cash;
  String? _idempotencyKey;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  String? _amountError(AppLocalizations l10n, String? value) =>
      amountProblemMessage(
        l10n,
        topUpAmountProblem(value ?? '', max: widget.balance),
        tooLarge: () => l10n.withdrawMoreThanBalance(formatTjs(widget.balance)),
      );

  void _formChanged() {
    _idempotencyKey = null;
    clearSubmitError();
  }

  void _fillBalance() {
    if (widget.balance <= 0) return;
    _amount.text = topUpAmountText(widget.balance);
    _formChanged();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final amount = parseTopUpAmount(_amount.text);
    if (amount == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final key = _idempotencyKey ??= createIdempotencyKey();
    await submitAndClose(() async {
      try {
        final wallet = await ref
            .read(studentWalletActionsProvider)
            .withdraw(
              studentId: widget.studentId,
              accountCode: widget.accountCode,
              amount: amount,
              method: _method,
              reason: _reason.text.trim(),
              idempotencyKey: key,
            );
        messenger.showSuccess(
          wallet == null
              ? l10n.withdrawDoneShort(formatTjs(amount))
              : l10n.withdrawDone(formatTjs(amount), formatTjs(wallet.balance)),
          event: ToastEvent.moneyOut,
        );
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
    final typed = topUpAmountProblem(_amount.text, max: widget.balance) == null
        ? parseTopUpAmount(_amount.text)
        : null;

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [_amount.text.trim(), _method, _reason.text.trim()],
      child: AppSheetFrame(
        title: l10n.withdrawTitle,
        subtitle: l10n.withdrawSubtitle(
          widget.studentName,
          formatTjs(widget.balance),
        ),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _amount,
                label: l10n.topUpAmountLabel,
                hint: '0',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [const AmountInputFormatter()],
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _formChanged(),
                validator: (value) => _amountError(l10n, value),
              ),
              if (widget.balance > 0) ...[
                const SizedBox(height: AppSpacing.s2),
                AppButton(
                  label: l10n.withdrawFillAll(formatTjs(widget.balance)),
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  onPressed: enabled ? _fillBalance : null,
                ),
              ],
              const SizedBox(height: AppSpacing.s4),
              AppLabeledField(
                label: l10n.withdrawMethodLabel,
                enabled: enabled,
                child: AppSegmented<TopUpMethod>(
                  segments: [
                    for (final method in TopUpMethod.values)
                      AppSegment(value: method, label: method.label(l10n)),
                  ],
                  selected: _method,
                  onChanged: (method) {
                    if (!enabled) return;
                    setState(() => _method = method);
                    _formChanged();
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppTextField(
                controller: _reason,
                label: l10n.reverseReasonLabel,
                hint: l10n.withdrawReasonHint,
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
                    fallback: l10n.withdrawError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: typed == null
                    ? l10n.withdrawTitle
                    : '${l10n.withdrawSubmit(formatTjs(typed))} · '
                          '${_method.label(l10n)}',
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
