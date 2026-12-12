import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/features/finance/data/finance_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_totals.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The period, search and payment method of the income or the expenses list; each keeps its own.
class CashFlowFilterController extends Notifier<CashFlowFilter> {
  CashFlowFilterController(this.type);

  final CashFlowType type;

  @override
  CashFlowFilter build() => const CashFlowFilter();

  void setPeriod(FinancePeriod period) =>
      state = state.copyWith(period: period);

  void setSearch(String value) => state = state.copyWith(search: value.trim());

  void setMethod(CashFlowMethodFilter? method) =>
      state = state.copyWith(method: () => method);
}

final cashFlowFilterProvider = NotifierProvider.autoDispose
    .family<CashFlowFilterController, CashFlowFilter, CashFlowType>(
      CashFlowFilterController.new,
    );

/// The totals of the period above the list. Filled by [CashFlowNotifier] from its first page, so
/// the sums and the rows come from one answer and always agree.
class CashFlowTotalsController extends Notifier<CashFlowTotals?> {
  CashFlowTotalsController(this.type);

  final CashFlowType type;

  @override
  CashFlowTotals? build() => null;

  void set(CashFlowTotals totals) => state = totals;
}

final cashFlowTotalsProvider = NotifierProvider.autoDispose
    .family<CashFlowTotalsController, CashFlowTotals?, CashFlowType>(
      CashFlowTotalsController.new,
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
          centerId: ref.read(centerIdFilterProvider),
        );
    if (pageNumber == 1 && ref.mounted) {
      ref.read(cashFlowTotalsProvider(type).notifier).set(report.totals);
    }
    return report.rows;
  }
}

final cashFlowProvider = AsyncNotifierProvider.autoDispose
    .family<CashFlowNotifier, PagedState<CashFlowRow>, CashFlowType>(
      CashFlowNotifier.new,
    );
