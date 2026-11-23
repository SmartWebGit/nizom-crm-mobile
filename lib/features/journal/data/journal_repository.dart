import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/shared/models/api_response.dart';

final journalRepositoryProvider = Provider<JournalRepository>(
  (ref) => JournalRepository(ref.watch(dioProvider)),
);

/// `/api/Journal/...` (`nizom-docs/api/journal.md`). A cluster subgroup uses the same routes with
/// its own group id.
class JournalRepository {
  JournalRepository(this._dio);

  final Dio _dio;

  /// `GET /Journal/{groupId}/months` -> `{ data: [{ year, month, monthName }] }`; `[]` if the
  /// group has no lessons.
  Future<List<JournalMonth>> getMonths(int groupId) {
    return guardApi(() async {
      final body = await _get('/Journal/$groupId/months');
      return ApiResponse<List<JournalMonth>>.fromJson(
        body,
        (data) => _list(data, JournalMonth.fromJson),
      ).data;
    });
  }

  /// `GET /Journal/{groupId}/lessons?year&month` -> `{ data: [lesson] }` in date order; `[]` for
  /// a month without lessons (not a 404).
  Future<List<JournalLesson>> getLessons(
    int groupId, {
    required int year,
    required int month,
  }) {
    return guardApi(() async {
      final body = await _get(
        '/Journal/$groupId/lessons',
        query: {'year': year, 'month': month},
      );
      return ApiResponse<List<JournalLesson>>.fromJson(
        body,
        (data) => _list(data, JournalLesson.fromJson),
      ).data;
    });
  }

  /// `GET /Journal/{groupId}/lesson?lessonId` -> `{ data: lesson with students }`.
  Future<JournalDay> getDay(int groupId, int lessonId) {
    return guardApi(() async {
      final body = await _get(
        '/Journal/$groupId/lesson',
        query: {'lessonId': lessonId},
      );
      return ApiResponse<JournalDay>.fromJson(
        body,
        (data) => JournalDay.fromJson(data as Map<String, dynamic>),
      ).data;
    });
  }

  /// `PATCH /Journal/lesson/{lessonId}/batch`: topic, homework and several cells in one request.
  /// Marking attendance makes the server count the lesson as held. Errors worth knowing:
  /// 403 (not your lesson), 409 `PAYROLL_LOCKED` (the month is closed in payroll).
  Future<void> saveLesson(int lessonId, JournalLessonUpdate update) {
    return guardApi(() async {
      await _dio.patch<Object?>(
        '/Journal/lesson/$lessonId/batch',
        data: update.toJson(),
      );
    });
  }

  /// `PUT /Journal/lesson/{lessonId}/held` with `{ isHeld }`: marks the lesson as held by hand or
  /// takes the mark off. A lesson in the future cannot be marked (400).
  Future<void> setHeld(int lessonId, {required bool isHeld}) {
    return guardApi(() async {
      await _dio.put<Object?>(
        '/Journal/lesson/$lessonId/held',
        data: {'isHeld': isHeld},
      );
    });
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    final body = response.data;
    if (body == null) throw const ApiException(kind: ApiErrorKind.unknown);
    return body;
  }

  static List<T> _list<T>(
    Object? data,
    T Function(Map<String, dynamic> json) fromJson,
  ) => [
    if (data is List)
      for (final item in data)
        if (item is Map<String, dynamic>) fromJson(item),
  ];
}
