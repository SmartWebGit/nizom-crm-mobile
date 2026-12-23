import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_target.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_correction_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_manual_line_fields.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_reason_field.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// Money added to a person's month by hand: a bonus, a fine, an advance or a line of one's own
/// ("Другое"), with the reason the history keeps. With [adjustment] it changes one that is already
/// there: its kind stays. An advance is money given from the cash desk right away, and says so.
class SalaryAdjustmentSheet extends ConsumerStatefulWidget {
  const SalaryAdjustmentSheet({
    super.key,
    this.target,
    this.adjustment,
    this.type,
    this.personName,
    this.isDraft = false,
  }) : assert((target == null) != (adjustment == null), 'Add or change');

  /// Where a new one goes.
  final PayrollTarget? target;

  /// The one to change.
  final PayrollAdjustment? adjustment;

  /// Fixed by the menu item that opened the form ("Выдать аванс"); `null`: the person picks.
  final PayrollAdjustmentType? type;

  /// Said under the title when the screen behind is not about one person.
  final String? personName;

  /// The month is not calculated yet.
  final bool isDraft;

  static Future<void> add(
    BuildContext context, {
    required PayrollTarget target,
    PayrollAdjustmentType? type,
    String? personName,
    bool isDraft = false,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => SalaryAdjustmentSheet(
      target: target,
      type: type,
      personName: personName,
      isDraft: isDraft,
    ),
  );

  static Future<void> edit(
    BuildContext context,
    PayrollAdjustment adjustment,
  ) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => SalaryAdjustmentSheet(adjustment: adjustment),
  );

  @override
  ConsumerState<SalaryAdjustmentSheet> createState() =>
      _SalaryAdjustmentSheetState();
}

class _SalaryAdjustmentSheetState extends ConsumerState<SalaryAdjustmentSheet>
    with SheetSubmit<SalaryAdjustmentSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.adjustment?.title);
  late final _amount = TextEditingController(
    text: switch (widget.adjustment?.amount) {
      final amount? => formatAmountInput(amount.abs()),
      null => '',
    },
  );
  late final _reason = TextEditingController(text: widget.adjustment?.reason);
  late PayrollAdjustmentType _type =
      widget.adjustment?.type ?? widget.type ?? PayrollAdjustmentType.bonus;
  late bool _takesOff = (widget.adjustment?.amount ?? 0) < 0;

  bool get _isManualLine => _type == PayrollAdjustmentType.manualLine;
  bool get _isAdvance => _type == PayrollAdjustmentType.advance;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(salaryCorrectionActionsProvider);
    final sum = parseAmountInput(_amount.text)!;
    final amount = _isManualLine && _takesOff ? -sum : sum;
    final reason = _reason.text.trim();
    final title = _isManualLine ? _title.text.trim() : '';
    await submitAndClose(() async {
      if (widget.adjustment case final adjustment?) {
        await actions.change(
          adjustment,
          amount: amount,
          reason: reason,
          title: title.isEmpty ? null : title,
        );
        messenger.showSuccess(l10n.salaryAdjustmentSaved);
        return;
      }
      await actions.add(
        target: widget.target!,
        type: _type,
        amount: amount,
        reason: reason,
        title: title,
      );
      messenger.showSuccess(
        l10n.salaryAdjustmentAdded,
        event: _isAdvance ? ToastEvent.moneyOut : ToastEvent.saved,
      );
    });
  }

  String? _checkAmount(String? value) {
    final amount = parseAmountInput(value ?? '');
    return amount != null &&
            amount > 0 &&
            amount <= PayrollContractRules.rateMax
        ? null
        : context.l10n.payrollRateInvalid;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final readOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !readOnly;
    final error = submitError;
    final isNew = widget.adjustment == null;
    final picks = isNew && widget.type == null;
    final target = widget.target;
    const gap = SizedBox(height: AppSpacing.s3);
    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [
        _type,
        _title.text.trim(),
        _takesOff,
        _amount.text,
        _reason.text.trim(),
      ],
      child: AppSheetFrame(
        title: picks ? l10n.salaryAdjustmentTitle : _type.label(l10n),
        subtitle: widget.personName,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (target != null && (target.isNextMonth || widget.isDraft)) ...[
                AppFormHint(
                  target.isNextMonth
                      ? l10n.salaryAdjustmentNextHint
                      : l10n.salaryAdjustmentDraftHint,
                ),
                gap,
              ],
              if (picks) ...[
                AppChoiceChips<PayrollAdjustmentType>(
                  label: l10n.salaryAdjustmentType,
                  options: [
                    for (final type in PayrollAdjustmentType.manual)
                      AppSelectOption(value: type, label: type.label(l10n)),
                  ],
                  value: _type,
                  enabled: enabled,
                  onChanged: (type) {
                    _type = type;
                    clearSubmitError();
                  },
                ),
                gap,
              ],
              if (_isManualLine) ...[
                SalaryManualLineFields(
                  title: _title,
                  takesOff: _takesOff,
                  enabled: enabled,
                  onTitleChanged: clearSubmitError,
                  onSignChanged: (takesOff) {
                    _takesOff = takesOff;
                    clearSubmitError();
                  },
                ),
                gap,
              ],
              AppTextField(
                controller: _amount,
                label: l10n.salaryAdjustmentAmount,
                hint: '200',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [const AmountInputFormatter()],
                enabled: enabled,
                onChanged: (_) => clearSubmitError(),
                validator: _checkAmount,
              ),
              if (isNew && _isAdvance) ...[
                const SizedBox(height: AppSpacing.s1),
                AppFormHint(l10n.salaryAdvanceHint),
              ],
              gap,
              SalaryReasonField(
                controller: _reason,
                enabled: enabled,
                onChanged: clearSubmitError,
              ),
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  // The server takes no key against a repeat here: a second press after a lost
                  // answer would give the advance out twice.
                  message: isNew && error is ApiException && error.isAnswerLost
                      ? l10n.salaryAdjustmentUnsure
                      : formReasonMessage(
                          l10n,
                          error,
                          fallback: l10n.salaryActionError,
                        ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: isNew ? l10n.salaryAdjustmentSubmit : l10n.salarySave,
                loading: submitting,
                locked: readOnly,
                onPressed: submitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
