import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/clusters/data/form_data_with_image.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_form.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_draft.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';

final cohortsRepositoryProvider = Provider<CohortsRepository>(
  (ref) => CohortsRepository(ref.watch(dioProvider)),
);

/// What the staff change in cluster groups (`clusterGroupApi` on the web, `nizom-docs/api/clusters.md`
/// and `students.md`): the group, its subgroups, their teachers and dates, and its students. Roles
/// Admin, Manager and SuperAdmin; a group is always in the branch of its cluster.
class CohortsRepository {
  CohortsRepository(this._dio);

  final Dio _dio;

  static const _notFound = ApiException(kind: ApiErrorKind.notFound);

  String _subgroup(int cohortId, int subgroupId) =>
      '/ClusterGroup/$cohortId/subgroups/$subgroupId';

  /// `GET /api/ClusterGroup/simple`: every cluster group of the branch by name.
  Future<List<NamedItem>> getOptions() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/ClusterGroup/simple');
      return response.dataList(NamedItem.fromJson);
    });
  }

  /// `POST /api/ClusterGroup` (form-data): the group and all its subgroups at once.
  Future<void> create(CohortForm form) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/ClusterGroup',
        data: formDataWithImage(
          form.toFields(),
          imageKey: 'image',
          image: form.image,
        ),
      );
    });
  }

  /// `PUT /api/ClusterGroup` (form-data): the group's own fields.
  Future<void> update(int id, CohortEdit edit) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/ClusterGroup',
        data: formDataWithImage(
          edit.toFields(id),
          imageKey: 'image',
          image: edit.image,
        ),
      );
    });
  }

  /// `DELETE /api/ClusterGroup/{id}`.
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/ClusterGroup/$id');
    });
  }

  /// `POST /api/ClusterGroup/{id}/activate`: every student pays the first month and the journals
  /// of the subgroups begin. Returns the server's account of it.
  Future<String?> activate(int id) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/ClusterGroup/$id/activate',
      );
      return response.data?['message'] as String?;
    });
  }

  /// `POST /api/ClusterGroup/{id}/subgroups` (form-data).
  Future<void> addSubgroup(
    int cohortId,
    SubgroupDraft draft, {
    bool confirmMentorConflict = false,
  }) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/ClusterGroup/$cohortId/subgroups',
        data: FormData()
          ..fields.addAll([
            ...draft.toFields(),
            if (confirmMentorConflict)
              const MapEntry('confirmMentorConflicts', 'true'),
          ]),
      );
    });
  }

  /// `PUT /api/ClusterGroup/{id}/subgroups/{subgroupId}` (form-data), without a schedule.
  Future<void> updateSubgroup(
    int cohortId,
    int subgroupId,
    SubgroupEdit edit, {
    bool confirmMentorConflict = false,
  }) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        _subgroup(cohortId, subgroupId),
        data: formDataWithImage(
          edit.toFields(confirmConflicts: confirmMentorConflict),
          imageKey: 'Image',
          image: edit.image,
        ),
      );
    });
  }

  /// `DELETE /api/ClusterGroup/{id}/subgroups/{subgroupId}`; its journal stays.
  Future<void> deleteSubgroup(int cohortId, int subgroupId) {
    return guardApi(() async {
      await _dio.delete<JsonObject>(_subgroup(cohortId, subgroupId));
    });
  }

  /// `PUT .../subgroups/{subgroupId}/mentors` (§2): the whole team, the first is the main teacher.
  Future<void> setMentors(
    int cohortId,
    int subgroupId,
    List<int> mentorIds, {
    bool confirmMentorConflict = false,
  }) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '${_subgroup(cohortId, subgroupId)}/mentors',
        data: {
          'mentorIds': mentorIds,
          'confirmMentorConflicts': confirmMentorConflict,
        },
      );
    });
  }

  /// `GET .../subgroups/{subgroupId}`: the dates from tomorrow on and the time (§11).
  Future<SubgroupSchedule> getSchedule(int cohortId, int subgroupId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        _subgroup(cohortId, subgroupId),
      );
      return response.dataObject(SubgroupSchedule.fromJson, missing: _notFound);
    });
  }

  /// `PUT .../subgroups/{subgroupId}/lesson-dates` (§3): the lessons go on exactly these days from
  /// tomorrow on; earlier days are ignored by the server.
  Future<void> setLessonDates(
    int cohortId,
    int subgroupId, {
    required Iterable<DateTime> dates,
    required TimeOfDay start,
    required TimeOfDay end,
    bool confirmMentorConflict = false,
  }) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '${_subgroup(cohortId, subgroupId)}/lesson-dates',
        data: {
          'dates': [
            for (final day in dates.toList()..sort()) formatApiDate(day),
          ],
          'lessonStartTime': formatTime(start),
          'lessonEndTime': formatTime(end),
          'confirmMentorConflicts': confirmMentorConflict,
        },
      );
    });
  }

  /// `GET /api/ClusterGroup/{id}/students` (or `/left-students` with [left]), the whole list.
  Future<List<CohortStudent>> getStudents(int cohortId, {bool left = false}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/ClusterGroup/$cohortId/${left ? 'left-students' : 'students'}',
      );
      return response.page(CohortStudent.fromJson).data;
    });
  }

  /// `POST /api/ClusterGroup/{id}/students`: into a running group each pays the month at once.
  Future<CohortStudentsAdded> addStudents(int cohortId, List<int> studentIds) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/ClusterGroup/$cohortId/students',
        data: {'studentIds': studentIds},
      );
      return response.dataObject(
        CohortStudentsAdded.fromJson,
        orElse: () => const CohortStudentsAdded(),
      );
    });
  }

  /// `POST /api/ClusterGroup/{id}/students/{studentId}/leave` with the reason.
  Future<void> leave(int cohortId, int studentId, String reason) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/ClusterGroup/$cohortId/students/$studentId/leave',
        data: {'reason': reason.trim()},
      );
    });
  }

  /// `code` of "the group started today with an earlier payment start: say how the first period
  /// is paid" (nothing saved).
  static const firstPeriodRequiredCode = 'JOIN_FIRST_PERIOD_REQUIRED';

  /// `POST /api/ClusterGroup/transfer`: into another group of the same branch. Returns the
  /// server's summary (whose price difference or payment to settle by hand), if it has one.
  Future<String?> transfer({
    required int fromCohortId,
    required int toCohortId,
    required List<int> studentIds,
    FirstPeriod? firstPeriod,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/ClusterGroup/transfer',
        data: {
          'sourceClusterGroupId': fromCohortId,
          'targetClusterGroupId': toCohortId,
          'studentIds': studentIds,
        },
        queryParameters: {'firstPeriod': ?firstPeriod?.apiValue},
      );
      return nonEmptyString(response.data?['message']);
    });
  }
}
