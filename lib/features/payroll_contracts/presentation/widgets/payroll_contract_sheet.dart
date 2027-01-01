import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/payroll_contract_draft.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/payroll_labels.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/providers/payroll_contracts_providers.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_components_field.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_term_field.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New contract", "New terms" and "Contract" (a version of a person's pay terms): the period, what
/// it pays for with the rates, a note. An edit can also delete the version. The server refuses a
/// period that touches an approved or paid month; its words reach the plate under the form.
class PayrollContractSheet extends ConsumerStatefulWidget {
  const PayrollContractSheet({
    super.key,
    required this.subject,
    this.contract,
    this.versions = const [],
    this.from,
    this.personName,
  });

  final PayrollSubject subject;

  /// The version to edit; `null` for a new one.
  final PayrollContract? contract;

  /// The versions the person already has: a new one starts with the pay in force and ends before
  /// the next of them.
  final List<PayrollContract> versions;

  /// The day a new contract starts, today by default: a teacher who has already held lessons needs
  /// one from the first of them.
  final DateTime? from;

  /// Said under the title of a new contract when the screen behind is not about one person.
  final String? personName;

  static Future<void> show(
    BuildContext context, {
    required PayrollSubject subject,
    PayrollContract? contract,
    List<PayrollContract> versions = const [],
    DateTime? from,
    String? personName,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => PayrollContractSheet(
      subject: subject,
      contract: contract,
      versions: versions,
      from: from,
      personName: personName,
    ),
  );

  @override
  ConsumerState<PayrollContractSheet> createState() =>
      _PayrollContractSheetState();
}

class _PayrollContractSheetState extends ConsumerState<PayrollContractSheet>
    with SheetSubmit<PayrollContractSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _draft = switch (widget.contract) {
    final contract? => PayrollContractDraft.edit(
      contract,
      kinds: widget.subject.kinds,
    ),
    null => PayrollContractDraft.create(
      kinds: widget.subject.kinds,
      versions: widget.versions,
      from: widget.from,
    ),
  };
  bool _tried = false;
  bool _deleting = false;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _edit(VoidCallback change) {
    setState(change);
    clearSubmitError();
  }

  Future<void> _submit() async {
    setState(() => _tried = true);
    final valid = validateForm(_formKey);
    final validPeriod = PayrollContractRules.validPeriod(
      _draft.from,
      _draft.to,
    );
    if (!valid || _draft.selected.isEmpty || !validPeriod) {
      return invalidFormFeedback();
    }
    final form = _draft.toForm();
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
    setState(() => _deleting = true);
    try {
      await submitAndClose(() async {
        await actions.delete(widget.subject, contract.id);
        messenger.showSuccess(l10n.payrollDeleted, event: ToastEvent.removed);
      });
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final contract = widget.contract;
    final isNew = contract == null;
    final current = isNew ? widget.versions.current : null;
    final isFirst = isNew && current == null;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    final theme = Theme.of(context);
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => _draft.values,
      child: AppSheetFrame(
        title: !isNew
            ? l10n.payrollEditTitle
            : isFirst
            ? l10n.payrollCreateTitle
            : l10n.payrollNewTermsTitle,
        subtitle: isNew ? widget.personName : payrollPeriod(l10n, contract),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PayrollTermField(
                from: _draft.from,
                to: _draft.to,
                current: current,
                errorText:
                    _tried &&
                        !PayrollContractRules.validPeriod(
                          _draft.from,
                          _draft.to,
                        )
                    ? l10n.clustersCohortTermInvalid
                    : null,
                enabled: enabled,
                onChanged: (from, to) => _edit(() {
                  _draft
                    ..from = from
                    ..to = to;
                }),
              ),
              gap,
              Text(l10n.payrollComponents, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.s2),
              PayrollComponentsField(
                kinds: widget.subject.kinds,
                selected: _draft.selected,
                rates: _draft.rates,
                byWorkedDays: _draft.byWorkedDays,
                enabled: enabled,
                onToggle: (kind) => _edit(() => _draft.toggle(kind)),
                onModeChanged: (value) =>
                    _edit(() => _draft.byWorkedDays = value),
                onEdited: clearSubmitError,
              ),
              if (_tried && _draft.selected.isEmpty)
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
                controller: _draft.note,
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
                label: isFirst
                    ? l10n.payrollCreateSubmit
                    : l10n.studentSaveSubmit,
                loading: submitting && !_deleting,
                locked: isReadOnly,
                onPressed: submitting ? null : _submit,
              ),
              if (!isNew) ...[
                gap,
                AppButton(
                  label: l10n.payrollDelete,
                  variant: AppButtonVariant.dangerOutline,
                  loading: _deleting,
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
