import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/clusters/data/clusters_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_form.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';

final clusterActionsProvider = Provider<ClusterActions>(ClusterActions.new);

/// What the staff do with a cluster: add, change, delete, and change its subject menu. After each,
/// what shows the cluster reloads here, in one place.
class ClusterActions {
  ClusterActions(this._ref);

  final Ref _ref;

  ClustersRepository get _repository => _ref.read(clustersRepositoryProvider);

  Future<void> create(ClusterForm form, {int? centerId}) async {
    await _repository.create(form, centerId: centerId);
    _reloadLists();
  }

  Future<void> update(int id, ClusterForm form, {required int centerId}) async {
    await _repository.update(id, form, centerId: centerId);
    _reload(id);
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    _reloadLists();
  }

  Future<void> addSubject(
    int clusterId, {
    int? subjectId,
    String? subjectName,
  }) async {
    await _repository.addSubject(
      clusterId,
      subjectId: subjectId,
      subjectName: subjectName,
    );
    _reload(clusterId);
    // A new subject by name joins the catalog too.
    if (subjectId == null) _ref.invalidate(subjectOptionsProvider);
  }

  Future<void> removeSubject(int clusterId, int subjectId) async {
    await _repository.removeSubject(clusterId, subjectId);
    _reload(clusterId);
  }

  void _reloadLists() => _ref
    ..invalidate(clustersListProvider)
    ..invalidate(clusterOptionsProvider);

  void _reload(int id) {
    _reloadLists();
    _ref.invalidate(clusterDetailProvider(id));
  }
}
