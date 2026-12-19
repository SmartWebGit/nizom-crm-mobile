import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/complaint_filter.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/receipt_complaint.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final complaintsRepositoryProvider = Provider<ComplaintsRepository>(
  (ref) => ComplaintsRepository(ref.watch(dioProvider)),
);

/// `GET /api/ReceiptComplaints` (`nizom-docs/api/online-receipt.md`): Manager (own branch) and
/// SuperAdmin (all, or one by `centerId`); Admin gets 403.
class ComplaintsRepository {
  ComplaintsRepository(this._dio);

  final Dio _dio;

  /// `POST /Export/cash-control/complaints`: every complaint of the chosen status, new ones
  /// first, not one page (Manager, SuperAdmin; the columns are the server's default).
  Future<ExcelFile> export({
    ComplaintFilter filter = ComplaintFilter.all,
    int? centerId,
  }) => downloadExcel(
    _dio,
    '/Export/cash-control/complaints',
    body: {
      'filter': {'status': ?filter.number, 'centerId': ?centerId},
      'columns': const <String>[],
    },
    fallbackName: 'complaints.xlsx',
  );

  /// A page of complaints, new ones first; the [filter] picks the status.
  Future<PaginatedResponse<ReceiptComplaint>> getPage({
    required int pageNumber,
    required int pageSize,
    ComplaintFilter filter = ComplaintFilter.all,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/ReceiptComplaints',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (filter.query != null) 'status': filter.query,
          'centerId': ?centerId,
        },
      );
      return response.page(ReceiptComplaint.fromJson);
    });
  }

  /// `POST /api/ReceiptComplaints/{id}/resolve`: closes the complaint with the [note] (1 to 1000
  /// characters) that says what was found. No money moves, so no `Idempotency-Key`.
  Future<void> resolve(int id, String note) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/ReceiptComplaints/$id/resolve',
        data: {'note': note},
      );
    });
  }
}
