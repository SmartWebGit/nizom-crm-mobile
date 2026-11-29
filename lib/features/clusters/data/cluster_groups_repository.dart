import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/shared/models/api_response.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final clusterGroupsRepositoryProvider = Provider<ClusterGroupsRepository>(
  (ref) => ClusterGroupsRepository(ref.watch(dioProvider)),
);

/// Cluster groups (`clusterGroupApi` on the web), reading only: a mentor changes nothing here.
class ClusterGroupsRepository {
  ClusterGroupsRepository(this._dio);

  final Dio _dio;

  /// `GET /api/ClusterGroup/filter` with the subgroups inside (`expand`). A role only gets the
  /// cluster groups it may see.
  Future<PaginatedResponse<ClusterGroup>> getPage({
    required int pageNumber,
    required int pageSize,
    String? name,
    GroupStatus? status,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/ClusterGroup/filter',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          'expand': true,
          if (name != null && name.isNotEmpty) 'Name': name,
          if (status != null) 'Status': status.value,
          'CenterId': ?centerId,
        },
      );
      final body = response.data;
      if (body == null) throw const ApiException(kind: ApiErrorKind.unknown);
      return PaginatedResponse<ClusterGroup>.fromJson(
        body,
        ClusterGroup.fromJson,
      );
    });
  }

  /// `GET /api/ClusterGroup/{id}` -> `{ data: ClusterGroup }`
  Future<ClusterGroup> getById(int id) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/ClusterGroup/$id',
      );
      final body = response.data;
      if (body == null) throw const ApiException(kind: ApiErrorKind.unknown);
      return ApiResponse<ClusterGroup>.fromJson(
        body,
        (data) => ClusterGroup.fromJson(data as Map<String, dynamic>),
      ).data;
    });
  }
}
