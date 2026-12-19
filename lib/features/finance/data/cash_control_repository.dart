import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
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
          ..._period(from, to, centerId),
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (withoutReceipt) 'withoutReceipt': true,
          ...?method?.query,
          'cashierId': ?cashierId,
        },
      );
      return response.page(CashOperation.fromJson);
    });
  }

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
          ..._period(from, to, centerId),
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          'kind': ?kind?.value,
          'cashierId': ?cashierId,
        },
      );
      return response.page(CashCorrection.fromJson);
    });
  }
}
