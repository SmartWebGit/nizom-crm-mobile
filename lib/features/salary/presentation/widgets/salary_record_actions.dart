import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_correction_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_steps.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_pay_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

enum _RecordStep { calculate, recalculate, carryDebt, approve, pay }

/// The next step of a record, one button pinned under it: count, count again when the data changed,
/// carry the debt over when the sum is below zero, approve, pay. The rarer steps are in "⋯"
/// (`SalaryRecordMoreButton`). One press at a time; a paused subscription locks it.
class SalaryRecordActions extends ConsumerStatefulWidget {
  const SalaryRecordActions({super.key, required this.record});

  final PayrollRecord record;

  /// Whether there is anything left to do for [role]: the screen has no bar for a paid month.
  static bool hasStep(PayrollRecord record, Role? role) =>
      _stepOf(record, role) != null;

  static _RecordStep? _stepOf(PayrollRecord record, Role? role) {
    final (step, action) = switch (record.status) {
      PayrollStatus.draft || PayrollStatus.cancelled => (
        _RecordStep.calculate,
        AppAction.financeSalaryCalculate,
      ),
      PayrollStatus.calculated when record.isStale => (
        _RecordStep.recalculate,
        AppAction.financeSalaryCalculate,
      ),
      PayrollStatus.calculated when record.netAmount < 0 => (
        _RecordStep.carryDebt,
        AppAction.financeSalaryCarryDebt,
      ),
      PayrollStatus.calculated => (
        _RecordStep.approve,
        AppAction.financeSalaryApprove,
      ),
      PayrollStatus.approved => (_RecordStep.pay, AppAction.financeSalaryPay),
      PayrollStatus.paid => (null, AppAction.financeSalaryPay),
    };
    return can(role, action) ? step : null;
  }

  @override
  ConsumerState<SalaryRecordActions> createState() =>
      _SalaryRecordActionsState();
}

class _SalaryRecordActionsState extends ConsumerState<SalaryRecordActions> {
  bool _busy = false;

  /// The button waits only for the server, not for the person in a sheet over it.
  Future<void> _whileBusy(Future<void> Function() request) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await request();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _run(_RecordStep step) {
    final l10n = context.l10n;
    final record = widget.record;
    final actions = ref.read(salaryActionsProvider);
    return switch (step) {
      _RecordStep.calculate || _RecordStep.recalculate => _whileBusy(
        () => runSalaryStep(
          context,
          () => actions.recalculate(record),
          done: l10n.salaryCalculated,
        ),
      ),
      _RecordStep.carryDebt => carrySalaryDebt(
        context,
        ref.read(salaryCorrectionActionsProvider),
        record.id,
      ),
      _RecordStep.approve => approveSalary(
        context,
        ref,
        recordId: record.id,
        netAmount: record.netAmount,
        roundedNetAmount: record.roundedNetAmount,
        unconfirmedLessons: record.unconfirmedLessonCount,
        whileBusy: _whileBusy,
      ),
      _RecordStep.pay => SalaryPaySheet.show(
        context,
        recordIds: [record.id],
        amount: record.netAmount,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final step = SalaryRecordActions._stepOf(
      widget.record,
      ref.watch(currentRoleProvider),
    );
    if (step == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          AppSpacing.s2,
          AppSpacing.screenH,
          AppSpacing.s3,
        ),
        child: AppButton(
          label: switch (step) {
            _RecordStep.calculate => l10n.salaryCalculate,
            _RecordStep.recalculate => l10n.salaryRecalculate,
            _RecordStep.carryDebt => l10n.salaryCarryDebt,
            _RecordStep.approve => l10n.salaryApprove,
            _RecordStep.pay => l10n.salaryPay,
          },
          variant: step == _RecordStep.pay
              ? AppButtonVariant.success
              : AppButtonVariant.primary,
          loading: _busy,
          locked: ref.watch(isReadOnlyProvider),
          onPressed: () => _run(step),
        ),
      ),
    );
  }
}
