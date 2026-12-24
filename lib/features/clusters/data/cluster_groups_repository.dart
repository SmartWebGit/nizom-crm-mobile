import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/expiring_subgroup.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final clusterGroupsRepositoryProvider = Provider<ClusterGroupsRepository>(
  (ref) => ClusterGroupsRepository(ref.watch(dioProvider)),
);

/// Cluster groups (`clusterGroupApi` on the web), reading only: what the staff change is in
/// `CohortsRepository`.
class ClusterGroupsRepository {
  ClusterGroupsRepository(this._dio);

  final Dio _dio;

  /// More than any branch has at once, so the home shows them all.
  static const int _expiringPageSize = 50;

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

  /// `GET /api/ClusterGroup/expiring-subgroups`: subgroups of the branch whose dates ran out or end
  /// within [daysAhead] days. The staff's; [centerId] is the branch a SuperAdmin picked.
  Future<List<ExpiringSubgroup>> expiringSubgroups({
    int daysAhead = 7,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/ClusterGroup/expiring-subgroups',
        queryParameters: {
          'daysAhead': daysAhead,
          'centerId': ?centerId,
          'pageNumber': 1,
          'pageSize': _expiringPageSize,
        },
      );
      return response.page(ExpiringSubgroup.fromJson).data;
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
