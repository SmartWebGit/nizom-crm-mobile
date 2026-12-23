import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_block.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_create.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';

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
      final response = await _get('/Journal/$groupId/months');
      return response.dataList(JournalMonth.fromJson);
    });
  }

  /// `GET /Journal/{groupId}/periods` -> `{ data: [{ id, name, from, to, lessonCount, isCurrent }] }`:
  /// the lesson blocks of a cluster subgroup that studies "by dates", oldest first; `[]` for every
  /// other group. A server without this route answers 404: no blocks either. (A group that is not
  /// there is a 404 of [getMonths] too, and that one is shown.)
  Future<List<JournalBlock>> getBlocks(int groupId) async {
    try {
      return await guardApi(() async {
        final response = await _get('/Journal/$groupId/periods');
        final blocks = response.dataList(JournalBlock.tryParse).nonNulls;
        return blocks.toList()..sort((a, b) => a.from.compareTo(b.from));
      });
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.notFound) return const [];
      rethrow;
    }
  }

  /// `GET /Journal/{groupId}/lessons?year&month` (or `periodId`) -> `{ data: [lesson] }` in date
  /// order; `[]` for a month without lessons (not a 404).
  Future<List<JournalLesson>> getLessons(int groupId, JournalPeriod period) {
    return guardApi(() async {
      final response = await _get(
        '/Journal/$groupId/lessons',
        query: period.query,
      );
      return response.dataList(JournalLesson.fromJson);
    });
  }

  /// `GET /Journal/{groupId}/lesson?lessonId` -> `{ data: lesson with students }`.
  Future<JournalDay> getDay(int groupId, int lessonId) {
    return guardApi(() async {
      final response = await _get(
        '/Journal/$groupId/lesson',
        query: {'lessonId': lessonId},
      );
      return response.dataObject(JournalDay.fromJson);
    });
  }

  /// `GET /Journal/{groupId}/month?year&month` (or `periodId`) -> `{ data: { lessons, progresses,
  /// ... } }`: the whole month or lesson block as a table. `null` for a month without lessons: the
  /// API answers 404 for it, which is "an empty month", not a failure. (The group itself exists by
  /// then: the months came first.)
  Future<JournalMonthGrid?> getMonthGrid(
    int groupId,
    JournalPeriod period,
  ) async {
    try {
      return await guardApi(() async {
        final response = await _get(
          '/Journal/$groupId/month',
          query: period.query,
        );
        return response.dataObject(JournalMonthGrid.fromJson);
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

  /// `POST /Export/journal` (`nizom-docs/api/export.md`, "Журнал группы"): the journal of [groupId]
  /// (a cluster subgroup too) from [from] to [to], both included, as an `.xlsx` file. The server
  /// allows at most a year; a period without lessons is 404. An error comes as JSON, so its kind is
  /// known by the status; the file comes only with 200.
  Future<Uint8List> exportJournal(
    int groupId, {
    required DateTime from,
    required DateTime to,
  }) {
    return guardApi(() async {
      final response = await _dio.post<List<int>>(
        '/Export/journal',
        data: {
          'filter': {
            'groupId': groupId,
            'from': formatApiDate(from),
            'to': formatApiDate(to),
          },
        },
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      return Uint8List.fromList(bytes);
    });
  }

  Future<Response<JsonObject>> _get(String path, {JsonObject? query}) =>
      _dio.get<JsonObject>(path, queryParameters: query);
}
