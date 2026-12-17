import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter_options.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_totals.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

/// One page of the income or expenses report: the period's [totals] and the page's [rows].
class CashFlowReport {
  const CashFlowReport({
    required this.totals,
    required this.rows,
    this.options = const CashFlowFilterOptions(),
  });

  final CashFlowTotals totals;
  final CashFlowFilterOptions options;
  final PaginatedResponse<CashFlowRow> rows;
}

/// The cash desk's day in one direction (`GET /api/Transaction/daily-report`): its totals and
/// every line, newest first.
class DailyCashReport {
  const DailyCashReport({required this.totals, required this.rows});

  factory DailyCashReport.fromJson(Map<String, dynamic> json) {
    final rows = json['transactions'];
    return DailyCashReport(
      totals: CashFlowTotals.fromJson(json),
      rows: [
        if (rows is List)
          for (final row in rows)
            if (row is Map<String, dynamic>) CashFlowRow.fromJson(row),
      ],
    );
  }

  final CashFlowTotals totals;
  final List<CashFlowRow> rows;
}
