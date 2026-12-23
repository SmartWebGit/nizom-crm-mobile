import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_line.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_correction_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_approve_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_reason_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// Runs one step of a person's month and says how it went: [done] when it worked, the server's
/// reason when it did not. The card, its "⋯" and the rows of the month do the same steps.
Future<void> runSalaryStep(
  BuildContext context,
  Future<void> Function() step, {
  String? done,
}) async {
  final l10n = context.l10n;
  // Read before the await: the toast still shows if the screen is left meanwhile.
  final messenger = ScaffoldMessenger.of(context);
  try {
    await step();
    if (done != null) messenger.showSuccess(done);
  } on Object catch (error) {
    messenger.showError(
      formReasonMessage(l10n, error, fallback: l10n.salaryActionError),
    );
  }
}

/// "Approve" of one person: asks first when there are dirams to round or lessons nobody marked as
/// held, because approval closes the month. [whileBusy] runs the request alone: nothing is on its way
/// to the server while the question is open.
Future<void> approveSalary(
  BuildContext context,
  WidgetRef ref, {
  required int recordId,
  required num netAmount,
  required num? roundedNetAmount,
  required int unconfirmedLessons,
  required Future<void> Function(Future<void> Function() request) whileBusy,
}) async {
  final actions = ref.read(salaryActionsProvider);
  final exact = await SalaryApproveSheet.ask(
    context,
    netAmount: netAmount,
    roundedNetAmount: roundedNetAmount,
    unconfirmedLessons: unconfirmedLessons,
  );
  if (exact == null || !context.mounted) return;
  await whileBusy(
    () => runSalaryStep(
      context,
      () => actions.approve(recordId, useExactAmounts: exact),
      done: context.l10n.salaryApproved,
    ),
  );
}

/// Moves a payout below zero to the next month, with the reason for the history.
Future<void> carrySalaryDebt(
  BuildContext context,
  SalaryCorrectionActions actions,
  int recordId,
) {
  final l10n = context.l10n;
  return SalaryReasonSheet.show(
    context,
    title: l10n.salaryCarryDebt,
    message: l10n.salaryCarryDebtMessage,
    submitLabel: l10n.salaryCarryDebt,
    done: l10n.salaryEventDebtCarried,
    onSubmit: (reason) => actions.carryDebt(recordId, reason),
  );
}

/// Takes the correction off a line. It goes back to the calculated sum; a line the calculation has
/// no more is gone with its correction.
Future<void> revertSalaryLine(
  BuildContext context,
  SalaryCorrectionActions actions,
  PayrollLine line,
) {
  final l10n = context.l10n;
  final gone = line.missingFromCalculation;
  final title = gone ? l10n.salaryAdjustmentDelete : l10n.salaryLineRevert;
  return SalaryReasonSheet.show(
    context,
    title: title,
    message: gone
        ? l10n.salaryAdjustmentDeleteMessage
        : l10n.salaryLineRevertMessage,
    submitLabel: title,
    done: gone ? l10n.salaryAdjustmentDeleted : l10n.salaryLineReverted,
    danger: gone,
    onSubmit: (reason) => actions.revertLine(line, reason),
  );
}
