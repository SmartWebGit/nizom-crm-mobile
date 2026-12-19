import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter_options.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_report.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_totals.dart';
import 'package:nizom_crm_mobile/features/finance/domain/monthly_report.dart';
import 'package:nizom_crm_mobile/features/finance/domain/transaction_draft.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';

final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => FinanceRepository(ref.watch(dioProvider)),
);

/// The branch's money: income and expenses, the till of a day, the month's report and manual
/// transactions (`nizom-docs/api/transactions.md`, `finance-daily-report.md`,
/// `finance-monthly-report.md`). Admin, Manager and SuperAdmin; the server keeps to the branch.
class FinanceRepository {
  FinanceRepository(this._dio);

  final Dio _dio;

  /// The filter of the income/expenses list, the same for the page and for the Excel file. The
  /// query takes one kind and one category as plain values, the export body as arrays
  /// ([asLists]); the rest is identical.
  static Map<String, Object> _filter({
    required CashFlowType type,
    required DateTime from,
    required DateTime to,
    required String search,
    required List<PaymentMethod> methods,
    required bool unknownMethod,
    required int? centerId,
    required int? cashierId,
    required String? kind,
    required TransactionCategory? category,
    required bool asLists,
  }) => {
    'type': type.value,
    'from': formatApiDate(from),
    'to': formatApiDate(to),
    if (search.isNotEmpty) 'search': search,
    if (methods.isNotEmpty) 'paymentMethod': [for (final m in methods) m.value],
    if (unknownMethod) 'unknownPaymentMethod': true,
    'centerId': ?centerId,
    'performedByUserId': ?cashierId,
    if (kind != null) 'typeKey': asLists ? [kind] : kind,
    if (category != null)
      'category': asLists ? [category.value] : category.value,
  };

  /// `GET /api/Transaction/report`: one page of the income or expenses of a period with the
  /// period's totals. [methods] keep only lines paid that way; [unknownMethod] adds the lines
  /// without a method.
  Future<CashFlowReport> report({
    required CashFlowType type,
    required DateTime from,
    required DateTime to,
    required int pageNumber,
    required int pageSize,
    String search = '',
    List<PaymentMethod> methods = const [],
    bool unknownMethod = false,
    int? centerId,
    int? cashierId,
    String? kind,
    TransactionCategory? category,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Transaction/report',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          ..._filter(
            type: type,
            from: from,
            to: to,
            search: search,
            methods: methods,
            unknownMethod: unknownMethod,
            centerId: centerId,
            cashierId: cashierId,
            kind: kind,
            category: category,
            asLists: false,
          ),
        },
        options: Options(listFormat: ListFormat.multi),
      );
      return CashFlowReport(
        totals: response.dataObject(CashFlowTotals.fromJson),
        options: response.dataObject(CashFlowFilterOptions.fromJson),
        rows: response.pageIn('transactions', CashFlowRow.fromJson),
      );
    });
  }

  /// `POST /api/Export/cash-flow`: every line of the income or expenses list with the same
  /// period, search and chips, all pages (Admin, Manager, SuperAdmin). The filter is the list's
  /// own; several values go as arrays (`nizom-docs/api/export.md`).
  Future<ExcelFile> exportReport({
    required CashFlowType type,
    required DateTime from,
    required DateTime to,
    String search = '',
    List<PaymentMethod> methods = const [],
    bool unknownMethod = false,
    int? centerId,
    int? cashierId,
    String? kind,
    TransactionCategory? category,
  }) => downloadExcel(
    _dio,
    '/Export/cash-flow',
    body: {
      'filter': _filter(
        type: type,
        from: from,
        to: to,
        search: search,
        methods: methods,
        unknownMethod: unknownMethod,
        centerId: centerId,
        cashierId: cashierId,
        kind: kind,
        category: category,
        asLists: true,
      ),
      'columns': const <String>[],
    },
    fallbackName: 'cash-flow.xlsx',
  );

  /// `GET /api/Transaction/daily-report`: every line of one day in one direction, with totals.
  Future<DailyCashReport> dailyReport({
    required DateTime date,
    required CashFlowType type,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Transaction/daily-report',
        queryParameters: {
          'date': formatApiDate(date),
          'type': type.value,
          'centerId': ?centerId,
        },
      );
      return response.dataObject(DailyCashReport.fromJson);
    });
  }

  /// `GET /api/Finance/monthly-report` for [month] of [year].
  Future<MonthlyReport> monthlyReport({
    required int year,
    required int month,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Finance/monthly-report',
        queryParameters: {'year': year, 'month': month, 'centerId': ?centerId},
      );
      return response.dataObject(MonthlyReport.fromJson);
    });
  }

  /// `POST /api/Transaction`: books a manual income or expense. Money moves, so the request
  /// carries [idempotencyKey]: one per filled form, the same on a resend. A SuperAdmin names the
  /// branch in [centerId]; everyone else books to their own.
  Future<void> create(
    TransactionDraft draft, {
    required String idempotencyKey,
    int? centerId,
  }) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Transaction',
        data: draft.toJson(centerId: centerId),
        options: withIdempotencyKey(idempotencyKey),
      );
    });
  }
}
