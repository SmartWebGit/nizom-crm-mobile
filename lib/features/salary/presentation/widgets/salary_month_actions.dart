import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/rounded_payout_note.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_approve_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_pay_sheet.dart';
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

class _SalaryMonthActionsState extends ConsumerState<SalaryMonthActions> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.salaryActionError),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _approve(List<PayrollCloseRow> rows) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final attention = rows
        .where((row) => row.level != PayrollCloseLevel.ready)
        .length;
    final title = l10n.salaryApproveManyTitle(rows.length);
    final message = attention == 0
        ? l10n.salaryApproveManyMessage
        : l10n.salaryApproveManyAttention(attention);
    var exact = false;
    if (rows.any(
      (row) => RoundedPayoutNote.differs(row.netAmount, row.roundedNetAmount),
    )) {
      final choice = await SalaryApproveSheet.show(
        context,
        netAmount: rows.fold<num>(0, (sum, row) => sum + row.netAmount),
        // The sum of the rounded rows, not the rounded sum: that is what is paid.
        roundedNetAmount: rows.fold<num>(
          0,
          (sum, row) => sum + (row.roundedNetAmount ?? row.netAmount),
        ),
        title: title,
        message: message,
      );
      if (choice == null || !mounted) return;
      exact = choice;
    } else {
      final confirmed = await showConfirmDialog(
        context,
        title: title,
        message: message,
        confirmLabel: l10n.salaryApprove,
      );
      if (!confirmed || !mounted) return;
    }
    await _run(() async {
      final result = await ref.read(salaryActionsProvider).approveBulk([
        for (final row in rows) row.recordId!,
      ], useExactAmounts: exact);
      if (result.failed == 0) {
        messenger.showSuccess(l10n.salaryApprovedMany(result.succeeded));
      } else {
        messenger.showWarning(
          l10n.salaryBulkPartial(
            result.succeeded,
            result.requested,
            result.failures.first.message ?? l10n.salaryBulkNoReason,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final month = widget.month;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    // A negative sum cannot be approved: it is carried over or corrected first.
    final toApprove = [
      for (final row in month.rows)
        if (row.recordId != null &&
            row.status == PayrollStatus.calculated &&
            row.netAmount >= 0)
          row,
    ];
    final toPay = month.recordIds(PayrollStatus.approved);
    const gap = SizedBox(height: AppSpacing.s2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (month.totals.notCalculatedCount > 0 ||
            month.totals.calculatedCount > 0) ...[
          AppButton(
            label: l10n.salaryCalculateAll,
            variant: AppButtonVariant.outline,
            loading: _busy,
            locked: isReadOnly,
            onPressed: () => _run(() async {
              final messenger = ScaffoldMessenger.of(context);
              final failed = await ref
                  .read(salaryActionsProvider)
                  .calculateAll();
              if (failed == 0) {
                messenger.showSuccess(l10n.salaryCalculated);
              } else {
                messenger.showWarning(l10n.salaryCalculatedWithErrors(failed));
              }
            }),
          ),
          gap,
        ],
        if (toApprove.isNotEmpty) ...[
          AppButton(
            label: l10n.salaryApproveMany(toApprove.length),
            loading: _busy,
            locked: isReadOnly,
            onPressed: () => _approve(toApprove),
          ),
          gap,
        ],
        if (toPay.isNotEmpty)
          AppButton(
            label: l10n.salaryPayMany(
              toPay.length,
              formatTjs(month.totals.approvedNetAmount),
            ),
            variant: AppButtonVariant.success,
            locked: isReadOnly || _busy,
            onPressed: () => SalaryPaySheet.show(
              context,
              recordIds: toPay,
              amount: month.totals.approvedNetAmount,
            ),
          ),
      ],
    );
  }
}
