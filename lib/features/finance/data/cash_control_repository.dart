import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final cashControlRepositoryProvider = Provider<CashControlRepository>(
  (ref) => CashControlRepository(ref.watch(dioProvider)),
);

/// The manager's check of the cash desk (`/api/CashControl/*`, `nizom-docs/api/cash-control.md`).
/// Manager and SuperAdmin only: an Admin is the cashier being checked and gets 403.
class CashControlRepository {
  CashControlRepository(this._dio);

  final Dio _dio;

  Map<String, Object?> _period(DateTime from, DateTime to, int? centerId) => {
    'from': formatApiDate(from),
    'to': formatApiDate(to),
    'centerId': ?centerId,
  };

  /// The filter of the operations tab, the same for the page and for the Excel file.
  Map<String, Object?> _operationsFilter({
    required DateTime from,
    required DateTime to,
    required bool withoutReceipt,
    required CashMethodFilter? method,
    required int? cashierId,
    required int? centerId,
  }) => {
    ..._period(from, to, centerId),
    if (withoutReceipt) 'withoutReceipt': true,
    ...?method?.query,
    'cashierId': ?cashierId,
  };

  /// The filter of the corrections tab, the same for the page and for the Excel file.
  Map<String, Object?> _correctionsFilter({
    required DateTime from,
    required DateTime to,
    required CashCorrectionKind? kind,
    required int? cashierId,
    required int? centerId,
  }) => {
    ..._period(from, to, centerId),
    'kind': ?kind?.value,
    'cashierId': ?cashierId,
  };

  /// `GET /summary`: totals, a line per cashier and the counts of what needs a look.
  Future<CashControlSummary> summary({
    required DateTime from,
    required DateTime to,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/CashControl/summary',
        queryParameters: _period(from, to, centerId),
      );
      return response.dataObject(CashControlSummary.fromJson);
    });
  }

  /// `GET /operations`: top-ups and refunds; [withoutReceipt] keeps those without a paper receipt.
  Future<PaginatedResponse<CashOperation>> operations({
    required DateTime from,
    required DateTime to,
    required int pageNumber,
    required int pageSize,
    bool withoutReceipt = false,
    CashMethodFilter? method,
    int? cashierId,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/CashControl/operations',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          ..._operationsFilter(
            from: from,
            to: to,
            withoutReceipt: withoutReceipt,
            method: method,
            cashierId: cashierId,
            centerId: centerId,
          ),
        },
      );
      return response.page(CashOperation.fromJson);
    });
  }

  /// `POST /Export/cash-control/operations`: every row of the tab with the same period and chips,
  /// not one page (Manager, SuperAdmin; the columns are the server's default).
  Future<ExcelFile> exportOperations({
    required DateTime from,
    required DateTime to,
    bool withoutReceipt = false,
    CashMethodFilter? method,
    int? cashierId,
    int? centerId,
  }) => _exportTab(
    'operations',
    _operationsFilter(
      from: from,
      to: to,
      withoutReceipt: withoutReceipt,
      method: method,
      cashierId: cashierId,
      centerId: centerId,
    ),
  );

  /// `POST /Export/cash-control/corrections`: every cancellation, refund, correction and discount
  /// of the tab, with the same period and chips.
  Future<ExcelFile> exportCorrections({
    required DateTime from,
    required DateTime to,
    CashCorrectionKind? kind,
    int? cashierId,
    int? centerId,
  }) => _exportTab(
    'corrections',
    _correctionsFilter(
      from: from,
      to: to,
      kind: kind,
      cashierId: cashierId,
      centerId: centerId,
    ),
  );

  Future<ExcelFile> _exportTab(String tab, Map<String, Object?> filter) =>
      downloadExcel(
        _dio,
        '/Export/cash-control/$tab',
        body: {'filter': filter, 'columns': const <String>[]},
        fallbackName: 'cash-control-$tab.xlsx',
      );

  /// `GET /corrections`: cancellations, refunds, corrections and discounts.
  Future<PaginatedResponse<CashCorrection>> corrections({
    required DateTime from,
    required DateTime to,
    required int pageNumber,
    required int pageSize,
    CashCorrectionKind? kind,
    int? cashierId,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/CashControl/corrections',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          ..._correctionsFilter(
            from: from,
            to: to,
            kind: kind,
            cashierId: cashierId,
            centerId: centerId,
          ),
        },
      );
      return response.page(CashCorrection.fromJson);
    });
  }
}
