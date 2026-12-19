import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/features/finance/data/finance_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter_options.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_totals.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The period, search and payment method of the income or the expenses list; each keeps its own.
class CashFlowFilterController extends Notifier<CashFlowFilter> {
  CashFlowFilterController(this.type);

  final CashFlowType type;

  @override
  CashFlowFilter build() => const CashFlowFilter();

  /// Another period has other cashiers, kinds and categories, so their chips are cleared.
  void setPeriod(FinancePeriod period) => state = CashFlowFilter(
    period: period,
    search: state.search,
    method: state.method,
  );

  void setSearch(String value) => state = state.copyWith(search: value.trim());

  void setMethod(CashFlowMethodFilter? method) =>
      state = state.copyWith(method: () => method);

  void setCashier(int? id) => state = state.copyWith(cashierId: () => id);

  void setKind(String? key) => state = state.copyWith(kind: () => key);

  void setCategory(TransactionCategory? category) =>
      state = state.copyWith(category: () => category);

  /// Clears the chips; the period and the search stay.
  void resetChips() =>
      state = CashFlowFilter(period: state.period, search: state.search);
}

final cashFlowFilterProvider = NotifierProvider.autoDispose
    .family<CashFlowFilterController, CashFlowFilter, CashFlowType>(
      CashFlowFilterController.new,
    );

/// The totals of one first page and the filter and branch they were asked for.
typedef CashFlowTotalsOf = ({
  CashFlowFilter filter,
  int? centerId,
  CashFlowTotals totals,
  CashFlowFilterOptions options,
});

/// The answers' totals, filled by [CashFlowNotifier] from its first page, so the sums and the rows
/// come from one answer and always agree. Read it through [cashFlowTotalsProvider].
class CashFlowTotalsController extends Notifier<CashFlowTotalsOf?> {
  CashFlowTotalsController(this.type);

  final CashFlowType type;

  @override
  CashFlowTotalsOf? build() => null;

  void set(
    CashFlowFilter filter,
    int? centerId,
    CashFlowTotals totals,
    CashFlowFilterOptions options,
  ) => state = (
    filter: filter,
    centerId: centerId,
    totals: totals,
    options: options,
  );
}

final _cashFlowTotalsStore = NotifierProvider.autoDispose
    .family<CashFlowTotalsController, CashFlowTotalsOf?, CashFlowType>(
      CashFlowTotalsController.new,
    );

/// The totals above the list; `null` while the filter or the branch shown is not the one they
/// were counted for (a new filter is loading, or its first page failed), so old sums never stand
/// over new rows.
final cashFlowTotalsProvider = Provider.autoDispose
    .family<CashFlowTotals?, CashFlowType>((ref, type) {
      final saved = ref.watch(_cashFlowTotalsStore(type));
      final current =
          saved != null &&
          saved.filter == ref.watch(cashFlowFilterProvider(type)) &&
          saved.centerId == ref.watch(centerIdFilterProvider);
      return current ? saved.totals : null;
    });

/// The choices of the cashier, kind and category chips: the last answer's, kept while a new
/// filter loads (they do not depend on the chips), empty before the first answer.
final cashFlowOptionsProvider = Provider.autoDispose
    .family<CashFlowFilterOptions, CashFlowType>(
      (ref, type) =>
          ref.watch(_cashFlowTotalsStore(type))?.options ??
          const CashFlowFilterOptions(),
    );

/// The income or the expenses of the period page by page, newest first; reloads from page 1 when
/// the filter or a SuperAdmin's branch changes.
class CashFlowNotifier extends PagedNotifier<CashFlowRow> {
  CashFlowNotifier(this.type);

  final CashFlowType type;

  @override
  Future<PagedState<CashFlowRow>> build() {
    ref
      ..watch(cashFlowFilterProvider(type))
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<CashFlowRow>> fetchPage(
    int pageNumber,
    int pageSize,
  ) async {
    final filter = ref.read(cashFlowFilterProvider(type));
    final centerId = ref.read(centerIdFilterProvider);
    final range = filter.period.range();
    final method = filter.method;
    final report = await ref
        .read(financeRepositoryProvider)
        .report(
          type: type,
          from: range.from,
          to: range.to,
          pageNumber: pageNumber,
          pageSize: pageSize,
          search: filter.search,
          methods: method?.methods ?? const [],
          unknownMethod: method == CashFlowMethodFilter.unknown,
          centerId: centerId,
          cashierId: filter.cashierId,
          kind: filter.kind,
          category: filter.category,
        );
    if (pageNumber == 1 && ref.mounted) {
      ref
          .read(_cashFlowTotalsStore(type).notifier)
          .set(filter, centerId, report.totals, report.options);
    }
    return report.rows;
  }
}

final cashFlowProvider = AsyncNotifierProvider.autoDispose
    .family<CashFlowNotifier, PagedState<CashFlowRow>, CashFlowType>(
      CashFlowNotifier.new,
    );

/// The Excel file of the income or the expenses on screen: the same period, search and chips.
final exportCashFlowProvider =
    Provider.family<Future<ExcelFile> Function(), CashFlowType>(
      (ref, type) => () {
        final filter = ref.read(cashFlowFilterProvider(type));
        final range = filter.period.range();
        final method = filter.method;
        return ref
            .read(financeRepositoryProvider)
            .exportReport(
              type: type,
              from: range.from,
              to: range.to,
              search: filter.search,
              methods: method?.methods ?? const [],
              unknownMethod: method == CashFlowMethodFilter.unknown,
              centerId: ref.read(centerIdFilterProvider),
              cashierId: filter.cashierId,
              kind: filter.kind,
              category: filter.category,
            );
      },
    );
