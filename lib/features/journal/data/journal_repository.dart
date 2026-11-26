import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_create.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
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

  /// `GET /Journal/{groupId}/month?year&month` -> `{ data: { lessons, progresses, ... } }`: the whole
  /// month as a table. `null` for a month without lessons: the API answers 404 for it, which is
  /// "an empty month", not a failure. (The group itself exists by then: the months came first.)
  Future<JournalMonthGrid?> getMonthGrid(
    int groupId, {
    required int year,
    required int month,
  }) async {
    try {
      return await guardApi(() async {
        final body = await _get(
          '/Journal/$groupId/month',
          query: {'year': year, 'month': month},
        );
        return ApiResponse<JournalMonthGrid>.fromJson(
          body,
          (data) => JournalMonthGrid.fromJson(data as Map<String, dynamic>),
        ).data;
      });
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.notFound) return null;
      rethrow;
    }
  }

  /// `PATCH /Journal/lesson/{lessonId}/batch`: topic, homework and several cells in one request.
  /// Marking attendance makes the server count the lesson as held. Errors worth knowing:
  /// 403 (not your lesson), 409 `PAYROLL_LOCKED` (the month is closed in payroll).
  Future<void> saveLesson(int lessonId, JournalLessonUpdate update) =>
      saveLessonBody(lessonId, update.toJson());

  /// The same request with a ready body: what the offline queue sends once the connection is back.
  Future<void> saveLessonBody(int lessonId, Map<String, dynamic> body) {
    return guardApi(() async {
      await _dio.patch<Object?>('/Journal/lesson/$lessonId/batch', data: body);
    });
  }

  /// `PATCH /Journal/entry/{entryId}`: one cell, saved at once (the month table has no draft). A
  /// `null` field is "do not change"; same errors as the batch.
  Future<void> saveEntry(JournalEntryUpdate update) {
    return guardApi(() async {
      await _dio.patch<Object?>(
        '/Journal/entry/${update.entryId}',
        data: update.toBody(),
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

  /// `POST /Journal/{groupId}/lesson`: a lesson on a date outside the schedule (`201`). `400` when
  /// the group already has a lesson that day; a date before today needs a `reason` (Manager and
  /// SuperAdmin only). A clash with another group comes back as 409 `MENTOR_TIME_CONFLICT`.
  Future<void> createLesson(int groupId, JournalLessonCreate create) {
    return guardApi(() async {
      await _dio.post<Object?>(
        '/Journal/$groupId/lesson',
        data: create.toJson(),
      );
    });
  }

  /// `DELETE /Journal/lesson/{lessonId}`: the lesson and all its cells go. A past lesson needs a
  /// `reason` in the query, and only Manager and SuperAdmin may cancel it.
  Future<void> cancelLesson(int lessonId, {String? reason}) {
    return guardApi(() async {
      await _dio.delete<Object?>(
        '/Journal/lesson/$lessonId',
        queryParameters: reason == null ? null : {'reason': reason},
      );
    });
  }

  /// `PUT /Journal/lessons/held` with `{ lessonIds, isHeld: true }`, up to 200 lessons. All or
  /// nothing: one refused lesson (400, 403) and none is marked.
  Future<void> setHeldBulk(List<int> lessonIds, {required bool isHeld}) {
    return guardApi(() async {
      await _dio.put<Object?>(
        '/Journal/lessons/held',
        data: {'lessonIds': lessonIds, 'isHeld': isHeld},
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
