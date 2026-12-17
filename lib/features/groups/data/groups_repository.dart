import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_option.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final groupsRepositoryProvider = Provider<GroupsRepository>(
  (ref) => GroupsRepository(ref.watch(dioProvider)),
);

class GroupsRepository {
  GroupsRepository(this._dio);

  final Dio _dio;

  /// `GET /api/Group/paginated`. Filter keys are the backend's: `Name`, `Status`, `CourseId`,
  /// `MentorId` (main or extra mentor), `CenterId`. A role only gets the groups it may see (mentor: own, student: own).
  Future<PaginatedResponse<Group>> getPage({
    required int pageNumber,
    required int pageSize,
    String? name,
    GroupStatus? status,
    int? courseId,
    int? mentorId,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Group/paginated',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (name != null && name.isNotEmpty) 'Name': name,
          if (status != null) 'Status': status.value,
          'CourseId': ?courseId,
          'MentorId': ?mentorId,
          'CenterId': ?centerId,
        },
      );
      return response.page(Group.fromJson);
    });
  }

  /// `GET /api/Group/my` -> `{ data: Group[] }`: every group of the signed-in mentor or student,
  /// course groups and cluster subgroups, without pages.
  Future<List<Group>> getMy() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Group/my');
      return response.dataList(Group.fromJson, required: true);
    });
  }

  /// `GET /api/Group/{id}` -> `{ data: Group }`
  Future<Group> getById(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Group/$id');
      return response.dataObject(Group.fromJson);
    });
  }

  /// `POST /api/Group` (`multipart/form-data`): a new course group in the person's branch. It
  /// starts inactive; the answer has no id. With [confirmConflicts] a busy teacher or classroom
  /// (409 `MENTOR_TIME_CONFLICT` / `CLASSROOM_TIME_CONFLICT`) is accepted.
  Future<void> create(GroupForm form, {bool confirmConflicts = false}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Group',
        data: FormData.fromMap(
          form.toFields(confirmConflicts: confirmConflicts),
        ),
      );
    });
  }

  /// `PUT /api/Group/{id}` (`multipart/form-data`): replaces a course group's fields. Its dates and
  /// status stay as they are; future lessons follow the new teacher, days and time.
  Future<void> update(int id, GroupForm form, {bool confirmConflicts = false}) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Group/$id',
        data: FormData.fromMap(
          form.toFields(confirmConflicts: confirmConflicts),
        ),
      );
    });
  }

  /// `PUT /api/Group/{id}` with the group's own [form] and a new picture (`Image`). Nothing about
  /// the lessons changes, so a busy teacher or classroom is accepted as it already was.
  Future<void> updateImage(
    int id,
    GroupForm form,
    List<int> bytes,
    String fileName,
  ) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Group/$id',
        data: FormData.fromMap({
          ...form.toFields(confirmConflicts: true),
          'Image': MultipartFile.fromBytes(bytes, filename: fileName),
        }),
      );
    });
  }

  /// Running course groups of the branch to put a student in (`GET /api/Group/paginated`,
  /// `Status=0`, one page of the most the server gives). Not-started and finished groups, and
  /// cluster subgroups, are left out, as on the web. With [anyStatus] the groups of every
  /// status come (for a journal that also has finished groups).
  Future<List<GroupOption>> getOptions({
    int? centerId,
    bool anyStatus = false,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Group/paginated',
        queryParameters: {
          'pageNumber': 1,
          'pageSize': optionsPageSize,
          if (!anyStatus) 'Status': GroupStatus.active.value,
          'CenterId': ?centerId,
        },
      );
      return response.page(GroupOption.fromJson).data;
    });
  }

  /// The most groups the server gives in one page.
  static const optionsPageSize = 200;

  /// `DELETE /api/Group/{id}`: hides a course group and its schedule. Refused (400) while
  /// students still study in it, or while paid months wait for the teachers' salary.
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Group/$id');
    });
  }
}
