import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final clusterGroupsRepositoryProvider = Provider<ClusterGroupsRepository>(
  (ref) => ClusterGroupsRepository(ref.watch(dioProvider)),
);

/// Cluster groups (`clusterGroupApi` on the web), reading only: what the staff change is in
/// `CohortsRepository`.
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
    int? clusterId,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/ClusterGroup/filter',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          'expand': true,
          if (name != null && name.isNotEmpty) 'Name': name,
          if (status != null) 'Status': status.value,
          'ClusterId': ?clusterId,
          'CenterId': ?centerId,
        },
      );
      return response.page(ClusterGroup.fromJson);
    });
  }

  /// `GET /api/ClusterGroup/{id}` -> `{ data: ClusterGroup }`
  Future<ClusterGroup> getById(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/ClusterGroup/$id');
      return response.dataObject(ClusterGroup.fromJson);
    });
  }
}
