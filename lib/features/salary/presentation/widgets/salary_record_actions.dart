import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/rounded_payout_note.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_approve_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_pay_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_reason_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// The next step of a record by its status: count, approve (or carry the debt over when the sum is
/// negative), pay, or take the approval back. One press at a time; a paused subscription locks them.
class SalaryRecordActions extends ConsumerStatefulWidget {
  const SalaryRecordActions({super.key, required this.record});

  final PayrollRecord record;

  @override
  ConsumerState<SalaryRecordActions> createState() =>
      _SalaryRecordActionsState();
}

class _SalaryRecordActionsState extends ConsumerState<SalaryRecordActions> {
  bool _busy = false;

  /// Runs a one-press action: the buttons stay shut until it ends, a failure is a toast.
  Future<void> _run(Future<void> Function() action, String fallback) async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error) {
      messenger.showError(formReasonMessage(l10n, error, fallback: fallback));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// A payout with dirams asks first whether to round it.
  Future<void> _approve() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final record = widget.record;
    var exact = false;
    if (RoundedPayoutNote.differs(record.netAmount, record.roundedNetAmount)) {
      final choice = await SalaryApproveSheet.show(
        context,
        netAmount: record.netAmount,
        roundedNetAmount: record.roundedNetAmount!,
        title: l10n.salaryApprove,
      );
      if (choice == null || !mounted) return;
      exact = choice;
    }
    await _run(() async {
      await ref
          .read(salaryActionsProvider)
          .approve(record.id, useExactAmounts: exact);
      messenger.showSuccess(l10n.salaryApproved);
    }, l10n.salaryActionError);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final record = widget.record;
    final actions = ref.read(salaryActionsProvider);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    const gap = SizedBox(height: AppSpacing.s2);
    final negative = record.netAmount < 0;

    return switch (record.status) {
      PayrollStatus.draft || PayrollStatus.cancelled => AppButton(
        label: l10n.salaryCalculate,
        loading: _busy,
        locked: isReadOnly,
        onPressed: () =>
            _run(() => actions.recalculate(record), l10n.salaryActionError),
      ),
      PayrollStatus.calculated => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (negative) ...[
            Text(
              l10n.salaryNegativeHint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
            gap,
            AppButton(
              label: l10n.salaryCarryDebt,
              locked: isReadOnly,
              onPressed: () => SalaryReasonSheet.show(
                context,
                title: l10n.salaryCarryDebt,
                message: l10n.salaryCarryDebtMessage,
                submitLabel: l10n.salaryCarryDebt,
                onSubmit: (reason) => actions.carryDebt(record.id, reason),
              ),
            ),
          ] else
            AppButton(
              label: l10n.salaryApprove,
              loading: _busy,
              locked: isReadOnly,
              onPressed: _approve,
            ),
          if (record.isStale) ...[
            gap,
            AppButton(
              label: l10n.salaryRecalculate,
              variant: AppButtonVariant.outline,
              loading: _busy,
              locked: isReadOnly,
              onPressed: () => _run(
                () => actions.recalculate(record),
                l10n.salaryActionError,
              ),
            ),
          ],
        ],
      ),
      PayrollStatus.approved => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: l10n.salaryPay,
            variant: AppButtonVariant.success,
            locked: isReadOnly,
            onPressed: () => SalaryPaySheet.show(
              context,
              recordIds: [record.id],
              amount: record.netAmount,
            ),
          ),
          gap,
          AppButton(
            label: l10n.salaryUnapprove,
            variant: AppButtonVariant.dangerOutline,
            locked: isReadOnly,
            onPressed: () => SalaryReasonSheet.show(
              context,
              title: l10n.salaryUnapprove,
              message: l10n.salaryUnapproveMessage,
              submitLabel: l10n.salaryUnapprove,
              danger: true,
              onSubmit: (reason) => actions.unapprove(record.id, reason),
            ),
          ),
        ],
      ),
      PayrollStatus.paid => const SizedBox.shrink(),
    };
  }
}
