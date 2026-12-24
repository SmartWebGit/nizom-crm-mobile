import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/network/server_file.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/attention_item.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepository(ref.watch(dioProvider)),
);

/// The "Reports" section (`/api/Reports`, `nizom-docs/api/reports.md`). The catalog is already cut
/// by the role: a report or a column it lacks is not allowed. Admin and Manager always get their
/// own branch, so [centerId] is sent only for a SuperAdmin (`null` otherwise).
class ReportsRepository {
  ReportsRepository(this._dio);

  final Dio _dio;

  /// The most values one `/options` page gives.
  static const int optionsPageSize = 200;

  /// `GET /api/Reports/catalog`: every report the role may run.
  Future<List<ReportDef>> catalog() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Reports/catalog');
      return response.dataObject(
        ReportDef.listFromJson,
        orElse: () => const [],
      );
    });
  }

  /// `GET /api/Reports/options/{source}`: the values of a list filter, with the values of the
  /// filters it depends on ([depends], e.g. the course of the groups).
  Future<List<ReportOption>> options(
    String source, {
    Map<String, Object?> depends = const {},
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Reports/options/$source',
        queryParameters: {
          for (final entry in depends.entries)
            if (isFilterSet(entry.value)) entry.key: entry.value,
          'centerId': ?centerId,
          'pageNumber': 1,
          'pageSize': optionsPageSize,
        },
      );
      return response.dataList(ReportOption.fromJson).nonNulls.toList();
    });
  }

  /// `POST /api/Reports/{key}/run`: one page of the report.
  Future<ReportRun> run(
    String key,
    ReportQuery query, {
    required int pageNumber,
    required int pageSize,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/Reports/$key/run',
        data: query.toRequest(
          centerId: centerId,
          pageNumber: pageNumber,
          pageSize: pageSize,
        ),
      );
      final page = response.pageIn('rows', ReportRow.fromJson);
      return response.dataObject((data) => ReportRun.fromJson(data, page));
    });
  }

  /// `POST /api/Reports/{key}/export`: every row of the same request as an Excel file.
  Future<ExcelFile> export(String key, ReportQuery query, {int? centerId}) =>
      downloadExcel(
        _dio,
        '/Reports/$key/export',
        body: query.toRequest(centerId: centerId),
        fallbackName: '${key}_${dushanbeToday()}.xlsx',
      );

  /// `POST /api/Reports/{key}/pdf`: the same request as an A4 file, at most 10 columns and 2000 rows
  /// (400 with the reason otherwise).
  Future<ServerFile> pdf(String key, ReportQuery query, {int? centerId}) =>
      _pdf(
        '/Reports/$key/pdf',
        body: query.toRequest(centerId: centerId),
        name: key,
      );

  /// `GET /api/Reports/analytics/pdf`: the figures of the analytics beside the period before.
  Future<ServerFile> analyticsPdf({
    required DateTime from,
    required DateTime to,
    int? centerId,
  }) => _pdf(
    '/Reports/analytics/pdf',
    query: {
      'from': formatApiDate(from),
      'to': formatApiDate(to),
      'centerId': ?centerId,
    },
    name: 'analytics',
  );

  Future<ServerFile> _pdf(
    String path, {
    Object? body,
    Map<String, Object?>? query,
    required String name,
  }) async {
    final file = await requestServerFile(
      _dio,
      path,
      body: body,
      query: query,
      fallbackName: '${name}_${dushanbeToday()}.pdf',
    );
    return ServerFile(
      bytes: file.bytes,
      fileName: file.fileName,
      mimeType: ServerFile.pdfMimeType,
    );
  }

  /// `GET /api/Reports/analytics` from [from] to [to] (the server allows 92 days at most).
  Future<ReportAnalytics> analytics({
    required DateTime from,
    required DateTime to,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Reports/analytics',
        queryParameters: {
          'from': formatApiDate(from),
          'to': formatApiDate(to),
          'centerId': ?centerId,
        },
      );
      return response.dataObject(ReportAnalytics.fromJson);
    });
  }

  /// `GET /api/Reports/attention`: what needs attention in the branch today.
  Future<List<AttentionItem>> attention({int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Reports/attention',
        queryParameters: {'centerId': ?centerId},
      );
      return response.dataObject(
        AttentionItem.listFromJson,
        orElse: () => const [],
      );
    });
  }
}
