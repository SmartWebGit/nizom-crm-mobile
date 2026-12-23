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
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_failures.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_month_sums.dart';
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

/// What the money of the chosen month is made of: a second block of its screen, asked apart so that
/// the people do not wait for it.
final salaryMonthSumsProvider = FutureProvider.autoDispose<PayrollMonthSums>((
  ref,
) {
  final month = ref.watch(reportMonthProvider);
  return ref
      .watch(salaryRepositoryProvider)
      .monthSums(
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

/// The month and the open cards read their sums again: a step or a correction changed them. [money]
/// left the cash desk or came back to it, so its reports reload too.
void reloadSalary(Ref ref, {bool money = false}) {
  ref
    ..invalidate(salaryCloseProvider)
    ..invalidate(salaryMonthSumsProvider)
    ..invalidate(payrollRecordProvider);
  if (money) reloadCashReports(ref);
}

final salaryActionsProvider = Provider<SalaryActions>(SalaryActions.new);

/// The steps of a month's pay: count, approve, take back, pay. Corrections by hand are in
/// `SalaryCorrectionActions`. After each step the screen of the month and the card reload here.
/// After a refusal too: it often means that the screen is out of date (approved from the web), and
/// after a lost answer nobody knows whether the step went through.
class SalaryActions {
  SalaryActions(this._ref);

  final Ref _ref;

  SalaryRepository get _repository => _ref.read(salaryRepositoryProvider);

  /// Asks for the month and the open card again: something outside of them may have changed (lessons
  /// were marked as held).
  void reload() => reloadSalary(_ref);

  Future<Uint8List> payslipPdf(int recordId) =>
      _repository.payslipPdf(recordId);

  Future<String?> receiptUrl(int recordId) => _repository.receiptUrl(recordId);

  /// Every payslip of the month on screen, as one PDF.
  Future<Uint8List> payslipsPdf() {
    final month = _ref.read(reportMonthProvider);
    return _repository.payslipsPdf(
      month: month.month,
      year: month.year,
      centerId: _ref.read(effectiveCenterIdProvider),
    );
  }

  /// Counts everyone; answers who could not be counted and why.
  Future<List<PayrollFailure>> calculateAll() => _step(() {
    final month = _ref.read(reportMonthProvider);
    return _repository.calculateAll(
      month: month.month,
      year: month.year,
      centerId: _ref.read(effectiveCenterIdProvider),
    );
  });

  /// Counts one person of the month's list (a teacher or an employee).
  Future<void> calculateRow(PayrollCloseRow row) => _step(() {
    final month = _ref.read(reportMonthProvider);
    return _repository.calculate(
      mentorId: row.mentorId,
      employeeUserId: row.employeeUserId,
      month: month.month,
      year: month.year,
      centerId: _ref.read(effectiveCenterIdProvider),
    );
  });

  /// Counts the person of an open card again.
  Future<void> recalculate(PayrollRecord record) => _step(
    () => _repository.calculate(
      mentorId: record.mentorId,
      employeeUserId: record.employeeUserId,
      month: record.month,
      year: record.year,
      centerId: _ref.read(effectiveCenterIdProvider),
    ),
  );

  Future<void> approve(int id, {bool useExactAmounts = false}) =>
      _step(() => _repository.approve(id, useExactAmounts: useExactAmounts));

  Future<void> unapprove(int id, String reason) =>
      _step(() => _repository.unapprove(id, reason));

  Future<void> pay(
    int id, {
    required PaymentMethod method,
    required String notes,
    required String idempotencyKey,
  }) => _step(
    money: true,
    () => _repository.pay(
      id,
      method: method,
      notes: notes,
      idempotencyKey: idempotencyKey,
    ),
  );

  Future<PayrollBulkResult> approveBulk(
    List<int> ids, {
    bool useExactAmounts = false,
  }) => _step(
    () => _repository.approveBulk(ids, useExactAmounts: useExactAmounts),
  );

  Future<PayrollBulkResult> payBulk(
    List<int> ids, {
    required PaymentMethod method,
    required String notes,
  }) => _step(
    money: true,
    () => _repository.payBulk(ids, method: method, notes: notes),
  );

  Future<T> _step<T>(Future<T> Function() request, {bool money = false}) async {
    try {
      return await request();
    } finally {
      reloadSalary(_ref, money: money);
    }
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
final salaryPersonFilterProvider =
    NotifierProvider.autoDispose<
      FilterValue<SalaryPersonKind>,
      SalaryPersonKind?
    >(FilterValue.new);
