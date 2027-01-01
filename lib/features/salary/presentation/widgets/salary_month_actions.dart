import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_bulk_failures_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_pay_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_people_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

/// The month's three buttons: count everyone, approve the counted, pay the approved. A button shows
/// only when there is something for it; the server answers a bulk step record by record.
class SalaryMonthActions extends ConsumerStatefulWidget {
  const SalaryMonthActions({super.key, required this.month});

  final PayrollMonthClose month;

  @override
  ConsumerState<SalaryMonthActions> createState() => _SalaryMonthActionsState();
}

enum _MonthStep { calculate, approve, pay }

class _SalaryMonthActionsState extends ConsumerState<SalaryMonthActions> {
  _MonthStep? _active;

  bool get _busy => _active != null;

  /// One step at a time; the buttons wait till the month is read again.
  Future<void> _run(_MonthStep step, Future<void> Function() action) async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _active = step);
    try {
      await action();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.salaryActionError),
      );
    }
    // The step asked for the month again: the old sums are not for approving or paying any more.
    try {
      if (mounted && ref.read(salaryCloseProvider.exists)) {
        await ref.read(salaryCloseProvider.future);
      }
    } on Object {
      // The month's block says itself that it did not load.
    }
    if (mounted) setState(() => _active = null);
  }

  Future<void> _calculate() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final root = Navigator.of(context, rootNavigator: true);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.salaryCalculateAllTitle,
      message: l10n.salaryCalculateAllMessage,
      confirmLabel: l10n.salaryCalculate,
    );
    if (!confirmed || !mounted) return;
    await _run(_MonthStep.calculate, () async {
      final failures = await ref.read(salaryActionsProvider).calculateAll();
      if (failures.isEmpty) {
        messenger.showSuccess(l10n.salaryCalculated);
      } else if (root.mounted) {
        unawaited(
          SalaryBulkFailuresSheet.showUncounted(root.context, failures),
        );
      }
    });
  }

  Future<void> _approve(List<PayrollCloseRow> rows) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final root = Navigator.of(context, rootNavigator: true);
    final pick = await SalaryPeopleSheet.show(
      context,
      rows: rows,
      approving: true,
    );
    if (pick == null || !mounted) return;
    await _run(_MonthStep.approve, () async {
      final result = await ref.read(salaryActionsProvider).approveBulk([
        for (final row in pick.rows) row.recordId!,
      ], useExactAmounts: pick.exact);
      if (result.failed == 0) {
        messenger.showSuccess(l10n.salaryApprovedMany(result.succeeded));
      } else if (root.mounted) {
        unawaited(SalaryBulkFailuresSheet.show(root.context, result));
      }
    });
  }

  /// One person goes straight to the payment; of several, some can be left for later.
  Future<void> _pay(List<PayrollCloseRow> rows) async {
    var picked = rows;
    if (rows.length > 1) {
      final pick = await SalaryPeopleSheet.show(
        context,
        rows: rows,
        approving: false,
      );
      if (pick == null || !mounted) return;
      picked = pick.rows;
    }
    final paid = await SalaryPaySheet.show(
      context,
      recordIds: [for (final row in picked) row.recordId!],
      amount: picked.fold<num>(0, (sum, row) => sum + row.netAmount),
    );
    if (paid && mounted) await _run(_MonthStep.pay, () async {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final month = widget.month;
    final role = ref.watch(currentRoleProvider);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final canCalculate = can(role, AppAction.financeSalaryCalculate);
    final canApprove = can(role, AppAction.financeSalaryApprove);
    final canPay = can(role, AppAction.financeSalaryPay);
    // A negative sum cannot be approved: it is carried over or corrected first.
    final toApprove = [
      for (final row in month.rows)
        if (row.recordId != null &&
            row.status == PayrollStatus.calculated &&
            row.netAmount >= 0)
          row,
    ];
    final toPay = [
      for (final row in month.rows)
        if (row.recordId != null && row.status == PayrollStatus.approved) row,
    ];
    const gap = SizedBox(height: AppSpacing.s2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canCalculate &&
            (month.totals.notCalculatedCount > 0 ||
                month.totals.calculatedCount > 0)) ...[
          AppButton(
            label: l10n.salaryCalculateAll,
            variant: AppButtonVariant.outline,
            loading: _active == _MonthStep.calculate,
            locked: isReadOnly,
            onPressed: _busy ? null : _calculate,
          ),
          gap,
        ],
        if (canApprove && toApprove.isNotEmpty) ...[
          AppButton(
            label: l10n.salaryApproveMany(toApprove.length),
            loading: _active == _MonthStep.approve,
            locked: isReadOnly,
            onPressed: _busy ? null : () => _approve(toApprove),
          ),
          gap,
        ],
        if (canPay && toPay.isNotEmpty)
          AppButton(
            label: l10n.salaryPayMany(
              toPay.length,
              formatTjs(month.totals.approvedNetAmount),
            ),
            variant: AppButtonVariant.success,
            loading: _active == _MonthStep.pay,
            locked: isReadOnly,
            onPressed: _busy ? null : () => _pay(toPay),
          ),
      ],
    );
  }
}
