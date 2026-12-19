import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/finance/data/cash_control_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/filter_value.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The period every tab of the cash control looks at; this month at first, as on the web.
class CashControlPeriod extends Notifier<FinancePeriod> {
  @override
  FinancePeriod build() => FinancePeriod.thisMonth;

  void set(FinancePeriod period) => state = period;
}

final cashControlPeriodProvider =
    NotifierProvider.autoDispose<CashControlPeriod, FinancePeriod>(
      CashControlPeriod.new,
    );

/// The period's totals by cashier and the counts of what needs a look.
final cashControlSummaryProvider =
    FutureProvider.autoDispose<CashControlSummary>((ref) {
      final range = ref.watch(cashControlPeriodProvider).range();
      return ref
          .watch(cashControlRepositoryProvider)
          .summary(
            from: range.from,
            to: range.to,
            centerId: ref.watch(centerIdFilterProvider),
          );
    });

/// The cashier (`userId` of the summary) whose operations and corrections are shown; `null` = all.
/// The summary lists the cashiers of one branch and period, so a new one of either clears it.
class CashControlCashier extends FilterValue<int> {
  @override
  int? build() {
    ref
      ..watch(cashControlPeriodProvider)
      ..watch(centerIdFilterProvider);
    return null;
  }
}

final cashControlCashierProvider =
    NotifierProvider.autoDispose<CashControlCashier, int?>(
      CashControlCashier.new,
    );

/// Show only the top-ups and refunds without a printed receipt.
class CashWithoutReceipt extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final cashWithoutReceiptProvider =
    NotifierProvider.autoDispose<CashWithoutReceipt, bool>(
      CashWithoutReceipt.new,
    );

/// How the top-ups and refunds were paid; `null` = any way.
final cashMethodProvider =
    NotifierProvider.autoDispose<
      FilterValue<CashMethodFilter>,
      CashMethodFilter?
    >(FilterValue.new);

/// What the corrections are: cancellations, refunds, corrections or discounts; `null` = all.
final cashKindProvider =
    NotifierProvider.autoDispose<
      FilterValue<CashCorrectionKind>,
      CashCorrectionKind?
    >(FilterValue.new);

/// The period's top-ups and refunds, newest first.
class CashOperationsNotifier extends PagedNotifier<CashOperation> {
  @override
  Future<PagedState<CashOperation>> build() {
    ref
      ..watch(cashControlPeriodProvider)
      ..watch(cashWithoutReceiptProvider)
      ..watch(cashMethodProvider)
      ..watch(cashControlCashierProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<CashOperation>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlRepositoryProvider)
        .operations(
          from: range.from,
          to: range.to,
          pageNumber: pageNumber,
          pageSize: pageSize,
          withoutReceipt: ref.read(cashWithoutReceiptProvider),
          method: ref.read(cashMethodProvider),
          cashierId: ref.read(cashControlCashierProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final cashOperationsProvider =
    AsyncNotifierProvider.autoDispose<
      CashOperationsNotifier,
      PagedState<CashOperation>
    >(CashOperationsNotifier.new);

/// The period's cancellations, refunds, corrections and discounts, newest first.
class CashCorrectionsNotifier extends PagedNotifier<CashCorrection> {
  @override
  Future<PagedState<CashCorrection>> build() {
    ref
      ..watch(cashControlPeriodProvider)
      ..watch(cashKindProvider)
      ..watch(cashControlCashierProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<CashCorrection>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlRepositoryProvider)
        .corrections(
          from: range.from,
          to: range.to,
          pageNumber: pageNumber,
          pageSize: pageSize,
          kind: ref.read(cashKindProvider),
          cashierId: ref.read(cashControlCashierProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final cashCorrectionsProvider =
    AsyncNotifierProvider.autoDispose<
      CashCorrectionsNotifier,
      PagedState<CashCorrection>
    >(CashCorrectionsNotifier.new);

/// The Excel file of the operations on screen: the same period, cashier and chips, every page.
final exportCashOperationsProvider = Provider<Future<ExcelFile> Function()>(
  (ref) => () {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlRepositoryProvider)
        .exportOperations(
          from: range.from,
          to: range.to,
          withoutReceipt: ref.read(cashWithoutReceiptProvider),
          method: ref.read(cashMethodProvider),
          cashierId: ref.read(cashControlCashierProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  },
);

/// The Excel file of the corrections on screen: the same period, cashier and kind, every page.
final exportCashCorrectionsProvider = Provider<Future<ExcelFile> Function()>(
  (ref) => () {
    final range = ref.read(cashControlPeriodProvider).range();
    return ref
        .read(cashControlRepositoryProvider)
        .exportCorrections(
          from: range.from,
          to: range.to,
          kind: ref.read(cashKindProvider),
          cashierId: ref.read(cashControlCashierProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  },
);
