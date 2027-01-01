import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_form.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_option.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_slot.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final classroomsRepositoryProvider = Provider<ClassroomsRepository>(
  (ref) => ClassroomsRepository(ref.watch(dioProvider)),
);

/// `/api/Classroom` (`nizom-docs/api/classrooms-schedule.md`). The list and the changes are for
/// SuperAdmin, Admin and Manager; one classroom and its schedule for anyone signed in.
class ClassroomsRepository {
  ClassroomsRepository(this._dio);

  final Dio _dio;

  /// The most `GET /api/Classroom` gives in one page; a branch has far fewer rooms.
  static const maxPageSize = 200;

  /// `GET /api/Classroom` -> the classrooms of the person's branch (SuperAdmin: every branch or
  /// [centerId]), inactive ones included, in "human" order (`nizom-docs/api/classrooms-schedule.md`).
  Future<List<ClassroomOption>> getAll({int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Classroom',
        queryParameters: {
          'pageNumber': 1,
          'pageSize': maxPageSize,
          'centerId': ?centerId,
        },
      );
      return response.page(ClassroomOption.fromJson).data;
    });
  }

  /// `GET /api/Classroom`: a page of the branch's classrooms by part of the [name] (a SuperAdmin:
  /// every branch, or [centerId]).
  Future<PaginatedResponse<Classroom>> getPage({
    required int pageNumber,
    required int pageSize,
    String name = '',
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Classroom',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (name.isNotEmpty) 'name': name,
          'centerId': ?centerId,
        },
      );
      return response.page(Classroom.fromJson);
    });
  }

  /// `GET /api/Classroom/{id}`; another branch's classroom is a 404.
  Future<Classroom> getById(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Classroom/$id');
      return response.dataObject(Classroom.fromJson, missing: _notFound);
    });
  }

  /// `GET /api/Classroom/{id}/schedule` for the one [day]: the stretches of the day from 08:00 to
  /// 22:00, free and taken in turn.
  Future<List<ClassroomSlot>> daySlots(int id, DateTime day) {
    return guardApi(() async {
      final date = formatApiDate(day);
      final response = await _dio.get<JsonObject>(
        '/Classroom/$id/schedule',
        queryParameters: {'startDate': date, 'endDate': date},
      );
      return response.dataObject(
        (data) => [
          for (final item in data['availableTimeSlots'] as List? ?? const [])
            if (item is JsonObject) ClassroomSlot.fromJson(item),
        ],
        orElse: () => const [],
      );
    });
  }

  /// `POST /api/Classroom`: a new classroom in one's own branch; a SuperAdmin names it in
  /// [centerId]. The same name in the branch is a 400.
  Future<void> create(ClassroomForm form, {int? centerId}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Classroom',
        data: form.toCreateJson(centerId: centerId),
      );
    });
  }

  /// `PUT /api/Classroom`: replaces every field of classroom [id].
  Future<void> update(int id, ClassroomForm form) {
    return guardApi(() async {
      await _dio.put<JsonObject>('/Classroom', data: form.toUpdateJson(id));
    });
  }

  /// `DELETE /api/Classroom/{id}`: refused (400) while the room has active schedule rows.
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Classroom/$id');
    });
  }

  /// A classroom the API did not send: as the 404 it answers for another branch's room.
  static const _notFound = ApiException(
    kind: ApiErrorKind.notFound,
    statusCode: 404,
  );
}
