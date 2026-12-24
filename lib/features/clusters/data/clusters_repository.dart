import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/clusters/data/form_data_with_image.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_form.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final clustersRepositoryProvider = Provider<ClustersRepository>(
  (ref) => ClustersRepository(ref.watch(dioProvider)),
);

/// The clusters themselves, the programs (`clustersApi` on the web): Admin, Manager and SuperAdmin
/// (`AppAction.clusters*`). A SuperAdmin names the branch of a new one.
class ClustersRepository {
  ClustersRepository(this._dio);

  final Dio _dio;

  static const _notFound = ApiException(kind: ApiErrorKind.notFound);

  /// The form-data key of the cluster's picture, as the web writes it.
  static const _imageKey = 'imageFile';

  /// `GET /api/Cluster/filter`: a page of the branch's clusters.
  Future<PaginatedResponse<Cluster>> getPage({
    required int pageNumber,
    required int pageSize,
    String search = '',
    GroupStatus? status,
    int? durationInMonth,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Cluster/filter',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (search.isNotEmpty) 'Name': search,
          if (status != null) 'Status': status.value,
          'DurationInMonth': ?durationInMonth,
          'CenterId': ?centerId,
        },
      );
      return response.page(Cluster.fromJson);
    });
  }

  /// `GET /api/Cluster/{id}` with its subject menu.
  Future<Cluster> getById(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Cluster/$id');
      return response.dataObject(Cluster.fromJson, missing: _notFound);
    });
  }

  /// `GET /api/Cluster/simple`: every cluster by name, to pick one.
  Future<List<NamedItem>> getOptions() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Cluster/simple',
        queryParameters: {'pageNumber': 1, 'pageSize': 100},
      );
      return response.page(NamedItem.fromJson).data;
    });
  }

  /// `POST /api/Cluster` (form-data).
  Future<void> create(ClusterForm form, {int? centerId}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Cluster',
        data: formDataWithImage(
          form.toFields(centerId: centerId),
          imageKey: _imageKey,
          image: form.image,
        ),
      );
    });
  }

  /// `PUT /api/Cluster` (form-data); [centerId] is the cluster's own branch.
  Future<void> update(int id, ClusterForm form, {required int centerId}) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Cluster',
        data: formDataWithImage(
          form.toFields(id: id, centerId: centerId),
          imageKey: _imageKey,
          image: form.image,
        ),
      );
    });
  }

  /// `DELETE /api/Cluster/{id}`.
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Cluster/$id');
    });
  }

  /// `POST /api/Cluster/{id}/subjects`: a subject of the catalog ([subjectId]) or a new one by
  /// [subjectName], exactly one of the two.
  Future<void> addSubject(
    int clusterId, {
    int? subjectId,
    String? subjectName,
  }) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Cluster/$clusterId/subjects',
        data: subjectId != null
            ? {'subjectId': subjectId}
            : {'subjectName': subjectName?.trim()},
      );
    });
  }

  /// `DELETE /api/Cluster/{id}/subjects/{subjectId}`: refused while a group studies it.
  Future<void> removeSubject(int clusterId, int subjectId) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Cluster/$clusterId/subjects/$subjectId');
    });
  }

  /// `GET /api/Subject`: the catalog of subjects.
  Future<List<NamedItem>> getSubjects() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Subject');
      return response.dataList(NamedItem.fromJson);
    });
  }
}
