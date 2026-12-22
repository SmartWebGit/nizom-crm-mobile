import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/money_moved.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/features/salary/data/salary_repository.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/domain/salary_row_filter.dart';
import 'package:nizom_crm_mobile/shared/pagination/filter_value.dart';

/// A SuperAdmin has to pick a branch first: the server counts salary per branch and asks for it.
final salaryNeedsBranchProvider = Provider<bool>(
  (ref) =>
      ref.watch(currentRoleProvider) == Role.superAdmin &&
      ref.watch(effectiveCenterIdProvider) == null,
);

/// The closing screen of the chosen month (the month stepper is the reports' one).
final salaryCloseProvider = FutureProvider.autoDispose<PayrollMonthClose>((
  ref,
) {
  final month = ref.watch(reportMonthProvider);
  return ref
      .watch(salaryRepositoryProvider)
      .monthClose(
        month: month.month,
        year: month.year,
        centerId: ref.watch(effectiveCenterIdProvider),
      );
});

/// One record's card.
final payrollRecordProvider = FutureProvider.autoDispose
    .family<PayrollRecord, int>(
      (ref, id) => ref.watch(salaryRepositoryProvider).record(id),
    );

final salaryActionsProvider = Provider<SalaryActions>(SalaryActions.new);

/// What the manager does with a month's pay. After each, the screen of the month and the card
/// reload here; a payout or an advance also moves the cash desk, so its reports reload too.
class SalaryActions {
  SalaryActions(this._ref);

  final Ref _ref;

  SalaryRepository get _repository => _ref.read(salaryRepositoryProvider);

  Future<Uint8List> payslipPdf(int recordId) =>
      _repository.payslipPdf(recordId);

  /// Every payslip of the month on screen, as one PDF.
  Future<Uint8List> payslipsPdf() {
    final month = _ref.read(reportMonthProvider);
    return _repository.payslipsPdf(
      month: month.month,
      year: month.year,
      centerId: _ref.read(effectiveCenterIdProvider),
    );
  }

  /// Counts everyone; answers how many could not be counted.
  Future<int> calculateAll() async {
    final month = _ref.read(reportMonthProvider);
    final failed = await _repository.calculateAll(
      month: month.month,
      year: month.year,
      centerId: _ref.read(effectiveCenterIdProvider),
    );
    _reloadMonth();
    return failed;
  }

  /// Counts one person of the month's list (a teacher or an employee).
  Future<void> calculateRow(PayrollCloseRow row) async {
    final month = _ref.read(reportMonthProvider);
    await _repository.calculate(
      mentorId: row.mentorId,
      employeeUserId: row.employeeUserId,
      month: month.month,
      year: month.year,
      centerId: _ref.read(effectiveCenterIdProvider),
    );
    _reloadMonth(recordId: row.recordId);
  }

  /// Counts the person of an open card again.
  Future<void> recalculate(PayrollRecord record) async {
    await _repository.calculate(
      mentorId: record.mentorId,
      employeeUserId: record.employeeUserId,
      month: record.month,
      year: record.year,
      centerId: _ref.read(effectiveCenterIdProvider),
    );
    _reloadMonth(recordId: record.id);
  }

  Future<void> approve(int id, {bool useExactAmounts = false}) async {
    await _repository.approve(id, useExactAmounts: useExactAmounts);
    _reloadMonth(recordId: id);
  }

  Future<void> unapprove(int id, String reason) async {
    await _repository.unapprove(id, reason);
    _reloadMonth(recordId: id);
  }

  Future<void> pay(
    int id, {
    required PaymentMethod method,
    required String notes,
    required String idempotencyKey,
  }) async {
    await _repository.pay(
      id,
      method: method,
      notes: notes,
      idempotencyKey: idempotencyKey,
    );
    _reloadMonth(recordId: id, money: true);
  }

  Future<PayrollBulkResult> approveBulk(
    List<int> ids, {
    bool useExactAmounts = false,
  }) async {
    final result = await _repository.approveBulk(
      ids,
      useExactAmounts: useExactAmounts,
    );
    _reloadMonth();
    return result;
  }

  Future<PayrollBulkResult> payBulk(
    List<int> ids, {
    required PaymentMethod method,
    required String notes,
  }) async {
    final result = await _repository.payBulk(ids, method: method, notes: notes);
    _reloadMonth(money: result.succeeded > 0);
    return result;
  }

  Future<void> addAdjustment({
    required int recordId,
    required PayrollAdjustmentType type,
    required num amount,
    required String reason,
  }) async {
    await _repository.addAdjustment(
      recordId: recordId,
      type: type,
      amount: amount,
      reason: reason,
    );
    // An advance leaves the cash desk at once.
    _reloadMonth(
      recordId: recordId,
      money: type == PayrollAdjustmentType.advance,
    );
  }

  Future<void> deleteAdjustment(
    PayrollAdjustment adjustment,
    int recordId,
    String reason,
  ) async {
    await _repository.deleteAdjustment(adjustment.id, reason);
    _reloadMonth(
      recordId: recordId,
      money: adjustment.type == PayrollAdjustmentType.advance,
    );
  }

  Future<void> carryDebt(int recordId, String reason) async {
    await _repository.carryDebt(recordId, reason);
    _reloadMonth(recordId: recordId);
  }

  void _reloadMonth({int? recordId, bool money = false}) {
    _ref.invalidate(salaryCloseProvider);
    if (recordId != null) _ref.invalidate(payrollRecordProvider(recordId));
    if (money) reloadCashReports(_ref);
  }
}

/// The Excel file of the month's salary: the month on screen and the search above the people.
final exportSalaryProvider = Provider<Future<ExcelFile> Function()>(
  (ref) => () {
    final month = ref.read(reportMonthProvider);
    return ref
        .read(salaryRepositoryProvider)
        .exportMonth(
          month: month.month,
          year: month.year,
          search: ref.read(salarySearchProvider) ?? '',
          centerId: ref.read(effectiveCenterIdProvider),
        );
  },
);

/// The search and the chips above the month's people; `null` = all.
final salarySearchProvider =
    NotifierProvider.autoDispose<FilterValue<String>, String?>(FilterValue.new);
final salaryLevelFilterProvider =
    NotifierProvider.autoDispose<
      FilterValue<PayrollCloseLevel>,
      PayrollCloseLevel?
    >(FilterValue.new);
final salaryStatusFilterProvider =
    NotifierProvider.autoDispose<
      FilterValue<SalaryRowStatus>,
      SalaryRowStatus?
    >(FilterValue.new);
