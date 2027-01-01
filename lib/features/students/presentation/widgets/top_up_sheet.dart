import 'dart:math' as math;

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

/// "Accept a payment" at the desk (`POST /api/StudentAccounts/topup`): the sum, how it was paid
/// and a note; the button says the sum, so the person sees what goes in before pressing. One
/// `Idempotency-Key` per filled form: a second press after a lost answer brings no second payment.
/// Nothing closes the sheet while the request is on its way: a form opened anew has a new key, and
/// the same money would be taken twice.
class TopUpSheet extends ConsumerStatefulWidget {
  const TopUpSheet({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.accountCode,
    this.totalDue = 0,
    this.walletBalance = 0,
  });

  final int studentId;
  final String studentName;
  final String accountCode;

  /// What is left to pay; above zero, a quick-fill button types the remaining shortfall in.
  final num totalDue;

  /// Current wallet balance: subtracted from [totalDue] so the cashier does not double-charge.
  final num walletBalance;

  static const int maxNotesLength = 500;

  static Future<bool> show(
    BuildContext context, {
    required int studentId,
    required String studentName,
    required String accountCode,
    num totalDue = 0,
    num walletBalance = 0,
  }) async {
    final done = await showAppSheet<bool>(
      context,
      guarded: true,
      builder: (_) => TopUpSheet(
        studentId: studentId,
        studentName: studentName,
        accountCode: accountCode,
        totalDue: totalDue,
        walletBalance: walletBalance,
      ),
    );
    return done ?? false;
  }

  @override
  ConsumerState<TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends ConsumerState<TopUpSheet>
    with SheetSubmit<TopUpSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _notes = TextEditingController();
  TopUpMethod _method = TopUpMethod.cash;
  String? _idempotencyKey;

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _amountError(AppLocalizations l10n, String? value) =>
      amountProblemMessage(
        l10n,
        topUpAmountProblem(value ?? ''),
        tooLarge: () => l10n.topUpAmountTooLarge(formatTjs(topUpMaxAmount)),
      );

  /// Another form is another payment: it gets its own key. A resend of the same form keeps it,
  /// so a lost answer is not paid twice.
  void _formChanged() {
    _idempotencyKey = null;
    clearSubmitError();
  }

  num get _shortfall {
    if (widget.totalDue <= 0) return 0;
    final credit = widget.walletBalance > 0 ? widget.walletBalance : 0;
    final remaining = widget.totalDue - credit;
    if (remaining <= 0) return 0;
    return math.min<num>(remaining, topUpMaxAmount);
  }

  void _fillDue() {
    final amount = _shortfall;
    if (amount <= 0) return;
    _amount.text = topUpAmountText(amount);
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
            .topUp(
              studentId: widget.studentId,
              accountCode: widget.accountCode,
              amount: amount,
              method: _method,
              idempotencyKey: key,
              notes: _notes.text.trim(),
            );
        messenger.showSuccess(
          wallet == null
              ? l10n.topUpDoneShort(formatTjs(amount))
              : l10n.topUpDone(formatTjs(amount), formatTjs(wallet.balance)),
          event: ToastEvent.moneyIn,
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
    final typed = topUpAmountProblem(_amount.text) == null
        ? parseTopUpAmount(_amount.text)
        : null;

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [_amount.text.trim(), _method, _notes.text.trim()],
      child: AppSheetFrame(
        title: l10n.topUpTitle,
        subtitle: l10n.topUpSubtitle(widget.studentName, widget.accountCode),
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
              if (_shortfall > 0) ...[
                const SizedBox(height: AppSpacing.s2),
                AppButton(
                  label:
                      widget.walletBalance > 0 && _shortfall < widget.totalDue
                      ? l10n.topUpFillShortfall(formatTjs(_shortfall))
                      : l10n.topUpFillDue(formatTjs(_shortfall)),
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  onPressed: enabled ? _fillDue : null,
                ),
              ],
              const SizedBox(height: AppSpacing.s4),
              AppLabeledField(
                label: l10n.topUpMethodLabel,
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
                controller: _notes,
                label: l10n.topUpNotesLabel,
                hint: l10n.topUpNotesHint,
                enabled: enabled,
                maxLines: 2,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(TopUpSheet.maxNotesLength),
                ],
                onChanged: (_) => _formChanged(),
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.s3),
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.topUpError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: typed == null
                    ? l10n.topUpTitle
                    : '${l10n.topUpSubmit(formatTjs(typed))} · '
                          '${_method.label(l10n)}',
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
