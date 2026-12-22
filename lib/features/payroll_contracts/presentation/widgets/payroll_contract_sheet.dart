import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/payroll_labels.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/providers/payroll_contracts_providers.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_components_field.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New contract" and "Contract" (a version of a person's pay terms): the period, what it pays for
/// with the rates, a note. An edit can also delete the version. The server refuses a period that
/// touches an approved or paid month; its words reach the plate under the form.
class PayrollContractSheet extends ConsumerStatefulWidget {
  const PayrollContractSheet({super.key, required this.subject, this.contract});

  final PayrollSubject subject;

  /// The version to edit; `null` for a new one.
  final PayrollContract? contract;

  static Future<void> show(
    BuildContext context, {
    required PayrollSubject subject,
    PayrollContract? contract,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => PayrollContractSheet(subject: subject, contract: contract),
  );

  @override
  ConsumerState<PayrollContractSheet> createState() =>
      _PayrollContractSheetState();
}

class _PayrollContractSheetState extends ConsumerState<PayrollContractSheet>
    with SheetSubmit<PayrollContractSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _rates = {
    for (final kind in widget.subject.kinds) kind: TextEditingController(),
  };
  late final _description = TextEditingController(
    text: widget.contract?.description,
  );
  final _selected = <PayrollComponentKind>{};
  late DateTime _from;
  DateTime? _to;
  bool _byWorkedDays = false;
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    final contract = widget.contract;
    _from = contract?.effectiveFrom ?? parseDate(dushanbeToday())!;
    _to = contract?.effectiveTo;
    for (final item in contract?.components ?? const <PayrollComponent>[]) {
      final controller = _rates[item.kind];
      if (controller == null) continue;
      _selected.add(item.kind);
      controller.text = formatAmountInput(item.rate);
      if (item.kind.hasWorkedDaysMode) _byWorkedDays = item.fixedByWorkedDays;
    }
  }

  @override
  void dispose() {
    for (final controller in _rates.values) {
      controller.dispose();
    }
    _description.dispose();
    super.dispose();
  }

  /// The latest day the calendar offers: five years ahead, or the end the contract already has.
  DateTime get _latestDay {
    final limit = DateTime(parseDate(dushanbeToday())!.year + 5, 12, 31);
    final end = _to ?? _from;
    return end.isAfter(limit) ? end : limit;
  }

  void _edit(VoidCallback change) {
    setState(change);
    clearSubmitError();
  }

  Future<void> _submit() async {
    setState(() => _tried = true);
    final valid = validateForm(_formKey);
    if (!valid || _selected.isEmpty) return invalidFormFeedback();
    if (!PayrollContractRules.validPeriod(_from, _to)) return;
    final form = PayrollContractForm(
      effectiveFrom: _from,
      effectiveTo: _to,
      components: [
        for (final kind in widget.subject.kinds)
          if (_selected.contains(kind))
            PayrollComponent(
              kind: kind,
              rate: PayrollContractRules.parseRate(_rates[kind]!.text)!,
              fixedByWorkedDays: kind.hasWorkedDaysMode && _byWorkedDays,
            ),
      ],
      description: _description.text,
    );
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(payrollContractActionsProvider);
    final contract = widget.contract;
    await submitAndClose(() async {
      if (contract == null) {
        await actions.create(widget.subject, form);
        messenger.showSuccess(l10n.payrollCreated);
      } else {
        await actions.update(widget.subject, contract.id, form);
        messenger.showSuccess(l10n.payrollSaved);
      }
    });
  }

  Future<void> _delete() async {
    final contract = widget.contract;
    if (contract == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.payrollDeleteConfirm,
      message: l10n.payrollDeleteMessage,
      confirmLabel: l10n.payrollDelete,
      danger: true,
    );
    if (!confirmed || !mounted) return;
    final actions = ref.read(payrollContractActionsProvider);
    await submitAndClose(() async {
      await actions.delete(widget.subject, contract.id);
      messenger.showSuccess(l10n.payrollDeleted, event: ToastEvent.removed);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final contract = widget.contract;
    final isNew = contract == null;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    final theme = Theme.of(context);
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [
        _from,
        _to,
        _byWorkedDays,
        _description.text,
        for (final kind in widget.subject.kinds) ...[
          _selected.contains(kind),
          _rates[kind]!.text,
        ],
      ],
      child: AppSheetFrame(
        title: isNew ? l10n.payrollCreateTitle : l10n.payrollEditTitle,
        subtitle: isNew ? null : payrollPeriod(l10n, contract),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // From is required, the end may stay empty ("no end"): one calendar for both.
              AppDateRangeField(
                label: l10n.payrollTerm,
                from: _from,
                to: _to,
                openEnd: true,
                maxDate: _latestDay,
                enabled: enabled,
                onChanged: (from, to) => _edit(() {
                  _from = from;
                  _to = to;
                }),
              ),
              gap,
              Text(l10n.payrollComponents, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.s2),
              PayrollComponentsField(
                kinds: widget.subject.kinds,
                selected: _selected,
                rates: _rates,
                byWorkedDays: _byWorkedDays,
                enabled: enabled,
                onToggle: (kind) => _edit(
                  () => _selected.contains(kind)
                      ? _selected.remove(kind)
                      : _selected.add(kind),
                ),
                onModeChanged: (value) => _edit(() => _byWorkedDays = value),
                onEdited: clearSubmitError,
              ),
              if (_tried && _selected.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                  child: Text(
                    l10n.payrollComponentsMissing,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              AppTextField(
                controller: _description,
                label: l10n.payrollNote,
                hint: l10n.fieldOptional,
                enabled: enabled,
                minLines: 2,
                maxLines: 4,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    PayrollContractRules.descriptionMax,
                  ),
                ],
                onChanged: (_) => clearSubmitError(),
              ),
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.payrollSaveError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: isNew
                    ? l10n.payrollCreateSubmit
                    : l10n.studentSaveSubmit,
                loading: submitting,
                locked: isReadOnly,
                onPressed: submitting ? null : _submit,
              ),
              if (!isNew) ...[
                gap,
                AppButton(
                  label: l10n.payrollDelete,
                  variant: AppButtonVariant.dangerOutline,
                  locked: isReadOnly,
                  onPressed: submitting ? null : _delete,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
