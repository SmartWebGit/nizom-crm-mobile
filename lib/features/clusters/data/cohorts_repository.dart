import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/data/form_data_with_image.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_form.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_result.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_draft.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_lesson.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_plan.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule.dart';
import 'package:nizom_crm_mobile/features/groups/domain/activation_preview.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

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

  /// The code of a [reschedule] that changes the past without saying why (§13.4).
  static const reasonRequiredCode = 'PAST_EDIT_REASON_REQUIRED';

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

  /// `GET /api/ClusterGroup/{id}/activation-preview` (§14.2): what to ask before [activate].
  /// Changes nothing.
  Future<ActivationPreview> activationPreview(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/ClusterGroup/$id/activation-preview',
      );
      return response.dataObject(ActivationPreview.fromJson);
    });
  }

  /// `POST /api/ClusterGroup/{id}/activate`: every student pays the first period, as [firstPeriod]
  /// says when it began before today, and the journals of the subgroups begin. Returns the
  /// server's account of it.
  Future<String?> activate(int id, {FirstPeriod? firstPeriod}) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/ClusterGroup/$id/activate',
        queryParameters: {'firstPeriod': ?firstPeriod?.apiValue},
      );
      return response.data?['message'] as String?;
    });
  }

  /// `PUT /api/ClusterGroup/{id}/billing-start` (§14.1): payment periods count from [date], and
  /// with [months] the term is set from it. SuperAdmin and Manager only.
  Future<void> setBillingStart(int id, DateTime date, {int? months}) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/ClusterGroup/$id/billing-start',
        data: {'billingStartDate': formatApiDate(date), 'months': ?months},
      );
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

  /// `GET .../subgroups/{subgroupId}`: its days or dates from tomorrow on, the time and the term
  /// (§11).
  Future<SubgroupSchedule> getSchedule(int cohortId, int subgroupId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        _subgroup(cohortId, subgroupId),
      );
      return response.dataObject(SubgroupSchedule.fromJson, missing: _notFound);
    });
  }

  /// `GET .../subgroups/{subgroupId}/lesson-history` (§11.1): the lessons up to today with who
  /// taught each, the latest first.
  Future<PaginatedResponse<SubgroupLesson>> getLessonHistory(
    int cohortId,
    int subgroupId, {
    required int pageNumber,
    required int pageSize,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '${_subgroup(cohortId, subgroupId)}/lesson-history',
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );
      return response.page(SubgroupLesson.fromJson);
    });
  }

  /// `PUT .../subgroups/{subgroupId}/lesson-dates` (§3): the lessons go on exactly these days from
  /// tomorrow on; earlier days are ignored by the server. Days without a mentor in [plan] are shared
  /// out by the server, and the answer says who got which.
  Future<LessonDatesResult> setLessonDates(
    int cohortId,
    int subgroupId,
    SubgroupDatesPlan plan, {
    bool confirmMentorConflict = false,
  }) {
    return guardApi(() async {
      final response = await _dio.put<JsonObject>(
        '${_subgroup(cohortId, subgroupId)}/lesson-dates',
        data: {
          ...plan.toJson(),
          'confirmMentorConflicts': confirmMentorConflict,
        },
      );
      return response.dataObject(
        (json) => LessonDatesResult.of(plan, json),
        orElse: LessonDatesResult.new,
      );
    });
  }

  /// `PUT .../subgroups/{subgroupId}/reschedule` (§13.2): the lessons go on days of the week inside
  /// a term, rebuilt from tomorrow on. A finished subgroup with the new end ahead runs again.
  Future<void> reschedule(
    int cohortId,
    int subgroupId,
    SubgroupWeekPlan plan, {
    bool confirmMentorConflict = false,
  }) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '${_subgroup(cohortId, subgroupId)}/reschedule',
        data: {
          ...plan.toJson(),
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

  /// `POST /api/ClusterGroup/{id}/students`: into a running group each pays the current period at
  /// once, as [firstPeriod] says. A student who left comes back the same way.
  Future<CohortStudentsAdded> addStudents(
    int cohortId,
    List<int> studentIds, {
    FirstPeriod? firstPeriod,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/ClusterGroup/$cohortId/students',
        data: {'studentIds': studentIds},
        queryParameters: {'firstPeriod': ?firstPeriod?.apiValue},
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
}
