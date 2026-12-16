import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final auditRepositoryProvider = Provider<AuditRepository>(
  (ref) => AuditRepository(ref.watch(dioProvider)),
);

/// A period of days by Dushanbe, both ends included.
typedef AuditRange = ({DateTime from, DateTime to});

/// The read-only journals of the branch: the change history and the logins (`api/audit.md`), the
/// exports (`api/export.md`, "Журнал выгрузок"). Manager and SuperAdmin; [centerId] only for a
/// SuperAdmin (without it — every branch).
class AuditRepository {
  AuditRepository(this._dio);

  final Dio _dio;

  Map<String, Object?> _query(
    int pageNumber,
    int pageSize,
    AuditRange range,
    int? centerId,
  ) => {
    'from': formatApiDate(range.from),
    'to': formatApiDate(range.to),
    'pageNumber': pageNumber,
    'pageSize': pageSize,
    'centerId': ?centerId,
  };

  /// `GET /Audit/actions`: one action — one row, newest first.
  Future<PaginatedResponse<AuditAction>> actions({
    required int pageNumber,
    required int pageSize,
    required AuditRange range,
    AuditActionKind? action,
    String? entityType,
    int? userId,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Audit/actions',
        queryParameters: {
          ..._query(pageNumber, pageSize, range, centerId),
          'action': ?action?.key,
          'entityType': ?entityType,
          'userId': ?userId,
        },
      );
      return response.page(AuditAction.fromJson);
    });
  }

  /// `GET /Audit/actions/{id}`: every record of an action (the list gives at most 50).
  Future<AuditAction> action(String id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Audit/actions/${Uri.encodeComponent(id)}',
      );
      return response.dataObject(AuditAction.fromJson);
    });
  }

  /// `GET /Audit/{entityType}/{entityId}`: the whole history of one record, newest first, with no
  /// period. The type is case sensitive (`Student`, `Group`, `Mentor`, `User`...).
  Future<PaginatedResponse<AuditRecord>> history({
    required String entityType,
    required int entityId,
    required int pageNumber,
    required int pageSize,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Audit/${Uri.encodeComponent(entityType)}/$entityId',
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );
      return response.page(AuditRecord.fromJson);
    });
  }

  /// `GET /Export/logs`, newest first.
  Future<PaginatedResponse<ExportLog>> exportLogs({
    required int pageNumber,
    required int pageSize,
    required AuditRange range,
    String? exportType,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Export/logs',
        queryParameters: {
          ..._query(pageNumber, pageSize, range, centerId),
          'exportType': ?exportType,
        },
      );
      return response.page(ExportLog.fromJson);
    });
  }

  /// `GET /Audit/logins`, newest first.
  Future<PaginatedResponse<LoginLog>> logins({
    required int pageNumber,
    required int pageSize,
    required AuditRange range,
    LoginResult? result,
    bool failedOnly = false,
    int? userId,
    String? ipAddress,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Audit/logins',
        queryParameters: {
          ..._query(pageNumber, pageSize, range, centerId),
          'result': ?result?.key,
          if (failedOnly) 'failedOnly': true,
          'userId': ?userId,
          'ipAddress': ?ipAddress,
        },
      );
      return response.page(LoginLog.fromJson);
    });
  }
}
