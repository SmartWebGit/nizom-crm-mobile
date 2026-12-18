import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// A bonus, a fine or an advance for a record of the month, with the reason the history keeps.
/// An advance is money given from the cash desk right away, and the form says so.
class SalaryAdjustmentSheet extends ConsumerStatefulWidget {
  const SalaryAdjustmentSheet({super.key, required this.recordId});

  final int recordId;

  static Future<void> show(BuildContext context, {required int recordId}) =>
      showAppSheet<bool>(
        context,
        builder: (_) => SalaryAdjustmentSheet(recordId: recordId),
      );

  @override
  ConsumerState<SalaryAdjustmentSheet> createState() =>
      _SalaryAdjustmentSheetState();
}

class _SalaryAdjustmentSheetState extends ConsumerState<SalaryAdjustmentSheet>
    with SheetSubmit<SalaryAdjustmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  PayrollAdjustmentType _type = PayrollAdjustmentType.bonus;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final amount = PayrollContractRules.parseRate(_amount.text)!;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(salaryActionsProvider);
    await submitAndClose(() async {
      await actions.addAdjustment(
        recordId: widget.recordId,
        type: _type,
        amount: amount,
        reason: _reason.text.trim(),
      );
      messenger.showSuccess(l10n.salaryAdjustmentAdded);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);
    return AppSheetFrame(
      title: l10n.salaryAdjustmentTitle,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppChoiceChips<PayrollAdjustmentType>(
              label: l10n.salaryAdjustmentType,
              options: [
                for (final type in PayrollAdjustmentType.manual)
                  AppSelectOption(value: type, label: type.label(l10n)),
              ],
              value: _type,
              enabled: enabled,
              onChanged: (type) => setState(() {
                _type = type;
                clearSubmitError();
              }),
            ),
            if (_type == PayrollAdjustmentType.advance) ...[
              const SizedBox(height: AppSpacing.s2),
              Text(
                l10n.salaryAdvanceHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            gap,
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
              validator: (value) {
                final amount = PayrollContractRules.parseRate(value ?? '');
                return amount != null &&
                        amount > 0 &&
                        amount <= PayrollContractRules.rateMax
                    ? null
                    : l10n.payrollRateInvalid;
              },
            ),
            gap,
            AppTextField(
              controller: _reason,
              label: l10n.salaryReasonLabel,
              hint: l10n.salaryReasonHint,
              enabled: enabled,
              minLines: 2,
              maxLines: 4,
              inputFormatters: [LengthLimitingTextInputFormatter(500)],
              onChanged: (_) => clearSubmitError(),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.salaryReasonMissing
                  : null,
            ),
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.salaryActionError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.salaryAdjustmentSubmit,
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
