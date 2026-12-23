import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_line.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_correction_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_line_text.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_reason_field.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The final sum of a counted line instead of the server's one, with the reason the history keeps
/// (the web's "Исправить сумму"). A corrected line can also go back to the calculation.
class SalaryLineCorrectionSheet extends ConsumerStatefulWidget {
  const SalaryLineCorrectionSheet({
    super.key,
    required this.recordId,
    required this.line,
  });

  final int recordId;
  final PayrollLine line;

  /// `true`: saved; `false`: the person asked to take the correction off; `null`: closed.
  static Future<bool?> show(
    BuildContext context, {
    required int recordId,
    required PayrollLine line,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => SalaryLineCorrectionSheet(recordId: recordId, line: line),
  );

  @override
  ConsumerState<SalaryLineCorrectionSheet> createState() =>
      _SalaryLineCorrectionSheetState();
}

class _SalaryLineCorrectionSheetState
    extends ConsumerState<SalaryLineCorrectionSheet>
    with SheetSubmit<SalaryLineCorrectionSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.line.isCorrected ? formatAmountInput(widget.line.amount) : '',
  );
  late final _reason = TextEditingController(
    text: widget.line.correctionReason,
  );

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final actions = ref.read(salaryCorrectionActionsProvider);
    await submitUnlessDeclined(() async {
      try {
        await actions.correctLine(
          widget.recordId,
          widget.line,
          amount: parseAmountInput(_amount.text)!,
          reason: _reason.text.trim(),
        );
        messenger.showSuccess(l10n.salaryLineSaved);
        return true;
      } on ApiException catch (error) {
        if (error.code != payrollLineNotFoundCode) rethrow;
        // The card has already been read again without this line: the form has nothing to save.
        messenger.showError(errorMessage(l10n, error));
        if (mounted) navigator.pop();
        return false;
      }
    });
  }

  String? _checkAmount(String? value) {
    final amount = parseAmountInput(value ?? '');
    return amount != null && amount <= PayrollContractRules.rateMax
        ? null
        : context.l10n.salaryLineAmountInvalid;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final line = widget.line;
    final readOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !readOnly;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);
    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [_amount.text, _reason.text.trim()],
      child: AppSheetFrame(
        title: l10n.salaryLineCorrect,
        subtitle: line.title(l10n),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!line.missingFromCalculation) ...[
                FinanceLine(
                  label: l10n.salaryLineCountedLabel,
                  value: formatTjs(line.calculatedAmount ?? line.amount),
                ),
                gap,
              ],
              AppTextField(
                controller: _amount,
                label: l10n.salaryLineNewAmount,
                hint: '0',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [const AmountInputFormatter()],
                enabled: enabled,
                onChanged: (_) => clearSubmitError(),
                validator: _checkAmount,
              ),
              const SizedBox(height: AppSpacing.s1),
              AppFormHint(l10n.salaryLineAmountHint),
              gap,
              SalaryReasonField(
                controller: _reason,
                enabled: enabled,
                onChanged: clearSubmitError,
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
                label: l10n.salarySave,
                loading: submitting,
                locked: readOnly,
                onPressed: submitting ? null : _submit,
              ),
              if (line.correctionId != null) ...[
                const SizedBox(height: AppSpacing.s2),
                AppButton(
                  label: line.missingFromCalculation
                      ? l10n.salaryAdjustmentDelete
                      : l10n.salaryLineRevert,
                  variant: AppButtonVariant.text,
                  onPressed: enabled
                      ? () => Navigator.of(context).pop(false)
                      : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
