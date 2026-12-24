import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_off.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_actions.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The months of [payment] the server lets forgive (`canWriteOff`), past ones first.
List<StudentPaymentItem> writableOffDebts(StudentPaymentSummary? payment) => [
  if (payment != null)
    for (final item in [...payment.previousDebtItems, ...payment.items])
      if (item.canWriteOff && item.charge != null) item,
];

/// "Forgive a debt" (`POST /api/DebtWriteOffs`): which unpaid month and why. Not money: the
/// wallet and the till stay as they are, and it cannot be undone, as the sheet says on top.
class DebtWriteOffSheet extends ConsumerStatefulWidget {
  const DebtWriteOffSheet({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.debts,
  });

  final int studentId;
  final String studentName;

  /// The months that may be forgiven ([writableOffDebts]); never empty.
  final List<StudentPaymentItem> debts;

  static Future<bool> show(
    BuildContext context, {
    required int studentId,
    required String studentName,
    required List<StudentPaymentItem> debts,
  }) async {
    final done = await showAppSheet<bool>(
      context,
      guarded: true,
      builder: (_) => DebtWriteOffSheet(
        studentId: studentId,
        studentName: studentName,
        debts: debts,
      ),
    );
    return done ?? false;
  }

  @override
  ConsumerState<DebtWriteOffSheet> createState() => _DebtWriteOffSheetState();
}

class _DebtWriteOffSheetState extends ConsumerState<DebtWriteOffSheet>
    with SheetSubmit<DebtWriteOffSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();
  late DebtCharge? _charge = widget.debts.length == 1
      ? widget.debts.single.charge
      : null;
  bool _chargeMissing = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  String _debtLabel(AppLocalizations l10n, StudentPaymentItem item) {
    final year = item.year;
    final month = item.month;
    return [
      if (item.groupName.trim().isNotEmpty) item.groupName.trim(),
      if (year != null && month != null) formatMonthYear(l10n, month, year),
      formatTjs(item.balance),
    ].join(' · ');
  }

  Future<void> _submit() async {
    final charge = _charge;
    setState(() => _chargeMissing = charge == null);
    if (!validateForm(_formKey) || charge == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await submitAndClose(() async {
      await ref
          .read(financeActionsProvider)
          .writeOff(
            studentId: widget.studentId,
            charge: charge,
            reason: _reason.text.trim(),
          );
      messenger.showSuccess(l10n.writeOffDone, event: ToastEvent.removed);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    final enabled = !submitting && !isReadOnly;

    return UnsavedSheetGuard(
      values: () => [_charge, _reason.text],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.writeOffTitle,
        subtitle: widget.studentName,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.writeOffHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: context.appColors.soft(AppTone.warning).foreground,
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppSelect<DebtCharge>(
                label: l10n.writeOffMonthLabel,
                hint: l10n.writeOffMonthHint,
                labelAbove: true,
                enabled: enabled,
                value: _charge,
                errorText: _chargeMissing ? l10n.writeOffMonthMissing : null,
                options: [
                  for (final item in widget.debts)
                    AppSelectOption(
                      value: item.charge!,
                      label: _debtLabel(l10n, item),
                    ),
                ],
                onChanged: (charge) {
                  setState(() {
                    _charge = charge;
                    _chargeMissing = false;
                  });
                  clearSubmitError();
                },
              ),
              const SizedBox(height: AppSpacing.s4),
              AppTextField(
                controller: _reason,
                label: l10n.reverseReasonLabel,
                hint: l10n.writeOffReasonHint,
                enabled: enabled,
                maxLines: 2,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    DebtWriteOff.maxReasonLength,
                  ),
                ],
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    (value ?? '').trim().length < DebtWriteOff.minReasonLength
                    ? l10n.reasonTooShort(DebtWriteOff.minReasonLength)
                    : null,
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.s3),
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.writeOffError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: l10n.writeOffSubmit,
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
