import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_off.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final debtWriteOffsRepositoryProvider = Provider<DebtWriteOffsRepository>(
  (ref) => DebtWriteOffsRepository(ref.watch(dioProvider)),
);

/// Forgiven debts (`nizom-docs/api/debt-write-offs.md`): the journal and forgiving one month.
class DebtWriteOffsRepository {
  DebtWriteOffsRepository(this._dio);

  final Dio _dio;

  /// The most the journal gives in one page.
  static const maxPageSize = 200;

  /// The filter of the journal, the same for the page and for the Excel file.
  static Map<String, Object> _filter({
    required DateTime? from,
    required DateTime? to,
    required int? studentId,
    required int? groupId,
    required int? clusterGroupId,
    required int? centerId,
  }) => {
    if (from != null) 'from': formatApiDate(from),
    if (to != null) 'to': formatApiDate(to),
    'studentId': ?studentId,
    'groupId': ?groupId,
    'clusterGroupId': ?clusterGroupId,
    'centerId': ?centerId,
  };

  /// `GET /api/DebtWriteOffs`: newest first; [from] and [to] by the day of forgiving, included. A
  /// course group ([groupId]) and a cluster group ([clusterGroupId]) are two ids.
  Future<PaginatedResponse<DebtWriteOff>> page({
    required int pageNumber,
    required int pageSize,
    DateTime? from,
    DateTime? to,
    int? studentId,
    int? groupId,
    int? clusterGroupId,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/DebtWriteOffs',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          ..._filter(
            from: from,
            to: to,
            studentId: studentId,
            groupId: groupId,
            clusterGroupId: clusterGroupId,
            centerId: centerId,
          ),
        },
      );
      return response.page(DebtWriteOff.fromJson);
    });
  }

  /// `POST /api/Export/debt-write-offs`: every row of the journal with the same filter, not one
  /// page (Admin, Manager, SuperAdmin; the columns are the server's default).
  Future<ExcelFile> export({
    DateTime? from,
    DateTime? to,
    int? studentId,
    int? groupId,
    int? clusterGroupId,
    int? centerId,
  }) => downloadExcel(
    _dio,
    '/Export/debt-write-offs',
    body: {
      'filter': _filter(
        from: from,
        to: to,
        studentId: studentId,
        groupId: groupId,
        clusterGroupId: clusterGroupId,
        centerId: centerId,
      ),
      'columns': const <String>[],
    },
    fallbackName: 'debt-write-offs.xlsx',
  );

  /// `POST /api/DebtWriteOffs`: forgives the unpaid month [charge] for [reason]. It cannot be
  /// undone. SuperAdmin and Manager only.
  Future<void> writeOff({required DebtCharge charge, required String reason}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/DebtWriteOffs',
        data: {
          'cycleId': ?charge.cycleId,
          'clusterCycleId': ?charge.clusterCycleId,
          'reason': reason,
        },
      );
    });
  }
}
