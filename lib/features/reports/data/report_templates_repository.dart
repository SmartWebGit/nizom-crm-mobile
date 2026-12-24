import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_template.dart';

final reportTemplatesRepositoryProvider = Provider<ReportTemplatesRepository>(
  (ref) => ReportTemplatesRepository(ref.watch(dioProvider)),
);

/// The saved templates of the reports (`/api/Reports/templates`, `nizom-docs/api/reports.md`).
/// `centerId` is sent only for a SuperAdmin, as everywhere in the reports.
class ReportTemplatesRepository {
  ReportTemplatesRepository(this._dio);

  final Dio _dio;

  /// The most one page gives; a person has at most 100 of their own.
  static const int _pageSize = 200;

  /// The person's own templates of a report and the branch's shared ones, the shared first.
  Future<List<ReportTemplate>> list(String reportKey, {int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Reports/templates',
        queryParameters: {
          'reportKey': reportKey,
          'centerId': ?centerId,
          'pageNumber': 1,
          'pageSize': _pageSize,
        },
      );
      return response.page(ReportTemplate.fromJson).data;
    });
  }

  /// Creates a template, or changes the one with [id].
  Future<void> save(
    ReportTemplateDraft draft, {
    required String reportKey,
    int? id,
    int? centerId,
  }) {
    final body = draft.toRequest(reportKey: reportKey, centerId: centerId);
    return guardApi(
      () => id == null
          ? _dio.post<void>('/Reports/templates', data: body)
          : _dio.put<void>('/Reports/templates/$id', data: body),
    );
  }

  Future<void> delete(int id, {int? centerId}) {
    return guardApi(
      () => _dio.delete<void>(
        '/Reports/templates/$id',
        queryParameters: {'centerId': ?centerId},
      ),
    );
  }
}
