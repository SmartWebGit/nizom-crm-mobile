import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_form.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_income.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final coursesRepositoryProvider = Provider<CoursesRepository>(
  (ref) => CoursesRepository(ref.watch(dioProvider)),
);

/// `/api/Course` (`nizom-docs/api/courses.md`). The list, the card and the changes are for
/// SuperAdmin, Admin and Manager; `simple` is open to every role.
class CoursesRepository {
  CoursesRepository(this._dio);

  final Dio _dio;

  /// The most the short list gives in one page; not asked for a size, it stops at ten courses.
  static const optionsPageSize = 200;

  /// `GET /api/Course/simple` -> `{ data: [{ id, courseName }] }`: every course by name, to pick
  /// one. [centerId] narrows a SuperAdmin's list to a branch.
  Future<List<CourseOption>> simple({int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Course/simple',
        queryParameters: {
          'pageNumber': 1,
          'pageSize': optionsPageSize,
          'centerId': ?centerId,
        },
      );
      return response.dataList(CourseOption.fromJson);
    });
  }

  /// `GET /api/Course/filter`: a page of the branch's courses (a SuperAdmin: every branch, or
  /// [centerId]), by part of the [name] and the [status].
  Future<PaginatedResponse<Course>> getPage({
    required int pageNumber,
    required int pageSize,
    String name = '',
    GroupStatus? status,
    int? durationInMonth,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Course/filter',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (name.isNotEmpty) 'name': name,
          'status': ?status?.value,
          'durationInMonth': ?durationInMonth,
          'centerId': ?centerId,
        },
      );
      return response.page(Course.fromJson);
    });
  }

  /// `GET /api/Course/{id}`; a course of another branch, or a deleted one, is a 404.
  Future<Course> getById(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Course/$id');
      return response.dataObject(Course.fromJson, missing: _notFound);
    });
  }

  /// `GET /api/Course/{id}/groups` -> `{ data: { groups: [...], count } }`: every group of the
  /// course that is not deleted.
  Future<List<Group>> groups(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Course/$id/groups');
      return response.dataObject(
        (data) => [
          for (final item in data['groups'] as List? ?? const [])
            if (item is JsonObject) Group.fromJson(item),
        ],
        orElse: () => const [],
      );
    });
  }

  /// `GET /api/Course/income-stats` of [year]/[month], the row of course [courseId]; `null` when
  /// the course had nothing that month. Only a SuperAdmin passes [centerId] (others get 403).
  Future<CourseIncome?> income(
    int courseId, {
    required int year,
    required int month,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Course/income-stats',
        queryParameters: {'year': year, 'month': month, 'centerId': ?centerId},
      );
      return response
          .dataList(CourseIncome.fromJson)
          .where((row) => row.courseId == courseId && !row.isCluster)
          .firstOrNull;
    });
  }

  /// `POST /api/Course` (form-data). Admin and Manager add to their own branch; a SuperAdmin
  /// names it in [centerId].
  Future<void> create(CourseForm form, {int? centerId}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Course',
        data: _formData(form, centerId: centerId),
      );
    });
  }

  /// `PUT /api/Course` (form-data): replaces every field; the course stays in [centerId], its own
  /// branch, and keeps its picture.
  Future<void> update(int id, CourseForm form, {required int? centerId}) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Course',
        data: _formData(form, id: id, centerId: centerId),
      );
    });
  }

  static FormData _formData(CourseForm form, {int? id, int? centerId}) {
    final image = form.image;
    return FormData()
      ..fields.addAll(form.toFields(id: id, centerId: centerId))
      ..files.addAll([
        if (image != null)
          MapEntry(
            'ImageFile',
            MultipartFile.fromBytes(image.bytes, filename: image.name),
          ),
      ]);
  }

  /// `DELETE /api/Course/{id}`: refused (400) while the course has any group, finished ones too.
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Course/$id');
    });
  }

  /// A course the API did not send: as the 404 it answers for another branch's course.
  static const _notFound = ApiException(
    kind: ApiErrorKind.notFound,
    statusCode: 404,
  );
}
