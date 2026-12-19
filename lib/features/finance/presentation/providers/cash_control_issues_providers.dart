import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/finance/data/cash_control_issues_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The tabs of the cash control that look at a branch and a period, not at one cashier: the SMS
/// that did not reach the client, the suspicious numbers, the students who attend without paying
/// and the monthly charges that look wrong. The period and the branch are the screen's.

/// Payment SMS the client did not get, newest first.
class CashSmsProblemsNotifier extends PagedNotifier<SmsProblem> {
  @override
  Future<PagedState<SmsProblem>> build() {
    ref
      ..watch(cashControlPeriodProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<SmsProblem>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlIssuesRepositoryProvider)
        .smsProblems(
          from: range.from,
          to: range.to,
          pageNumber: pageNumber,
          pageSize: pageSize,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final cashSmsProblemsProvider =
    AsyncNotifierProvider.autoDispose<
      CashSmsProblemsNotifier,
      PagedState<SmsProblem>
    >(CashSmsProblemsNotifier.new);

/// Students who were at the lessons while their days are not paid, the strongest signal first.
class CashAttendingNotifier extends PagedNotifier<AttendingNotPaying> {
  @override
  Future<PagedState<AttendingNotPaying>> build() {
    ref
      ..watch(cashControlPeriodProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<AttendingNotPaying>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlIssuesRepositoryProvider)
        .attendingNotPaying(
          from: range.from,
          to: range.to,
          pageNumber: pageNumber,
          pageSize: pageSize,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final cashAttendingProvider =
    AsyncNotifierProvider.autoDispose<
      CashAttendingNotifier,
      PagedState<AttendingNotPaying>
    >(CashAttendingNotifier.new);

/// What was paid out of the cash desk in the period; the cashier chip narrows it, as on the web.
class CashExpensesNotifier extends PagedNotifier<CashExpense> {
  @override
  Future<PagedState<CashExpense>> build() {
    ref
      ..watch(cashControlPeriodProvider)
      ..watch(cashControlCashierProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<CashExpense>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlIssuesRepositoryProvider)
        .expenses(
          from: range.from,
          to: range.to,
          pageNumber: pageNumber,
          pageSize: pageSize,
          cashierId: ref.read(cashControlCashierProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final cashExpensesProvider =
    AsyncNotifierProvider.autoDispose<
      CashExpensesNotifier,
      PagedState<CashExpense>
    >(CashExpensesNotifier.new);

/// The suspicious numbers of the period; the server sends them without pages.
final cashSuspiciousPhonesProvider =
    FutureProvider.autoDispose<List<SuspiciousPhone>>((ref) {
      final range = ref.watch(cashControlPeriodProvider).range();
      return ref
          .watch(cashControlIssuesRepositoryProvider)
          .suspiciousPhones(
            from: range.from,
            to: range.to,
            centerId: ref.watch(centerIdFilterProvider),
          );
    });

/// The monthly charges that look wrong, for periods that began in the period; no pages.
final cashChargeAnomaliesProvider =
    FutureProvider.autoDispose<List<ChargeAnomaly>>((ref) {
      final range = ref.watch(cashControlPeriodProvider).range();
      return ref
          .watch(cashControlIssuesRepositoryProvider)
          .chargeAnomalies(
            from: range.from,
            to: range.to,
            centerId: ref.watch(centerIdFilterProvider),
          );
    });

/// The Excel files of the tabs above, with the period and the branch the tab shows.
final exportCashSmsProblemsProvider = Provider<Future<ExcelFile> Function()>(
  (ref) => () {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlIssuesRepositoryProvider)
        .exportSmsProblems(
          from: range.from,
          to: range.to,
          centerId: ref.read(centerIdFilterProvider),
        );
  },
);

final exportCashAttendingProvider = Provider<Future<ExcelFile> Function()>(
  (ref) => () {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlIssuesRepositoryProvider)
        .exportAttendingNotPaying(
          from: range.from,
          to: range.to,
          centerId: ref.read(centerIdFilterProvider),
        );
  },
);

final exportCashAnomaliesProvider = Provider<Future<ExcelFile> Function()>(
  (ref) => () {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlIssuesRepositoryProvider)
        .exportChargeAnomalies(
          from: range.from,
          to: range.to,
          centerId: ref.read(centerIdFilterProvider),
        );
  },
);

final exportCashExpensesProvider = Provider<Future<ExcelFile> Function()>(
  (ref) => () {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlIssuesRepositoryProvider)
        .exportExpenses(
          from: range.from,
          to: range.to,
          cashierId: ref.read(cashControlCashierProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  },
);
