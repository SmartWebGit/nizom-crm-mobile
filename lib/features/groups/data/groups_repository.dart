import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final groupsRepositoryProvider = Provider<GroupsRepository>(
  (ref) => GroupsRepository(ref.watch(dioProvider)),
);

class GroupsRepository {
  GroupsRepository(this._dio);

  final Dio _dio;

  /// `GET /api/Group/paginated`. Filter keys are the backend's: `Name`, `Status`, `CourseId`,
  /// `CenterId`. A role only gets the groups it may see (mentor: own, student: own).
  Future<PaginatedResponse<Group>> getPage({
    required int pageNumber,
    required int pageSize,
    String? name,
    GroupStatus? status,
    int? courseId,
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
}
