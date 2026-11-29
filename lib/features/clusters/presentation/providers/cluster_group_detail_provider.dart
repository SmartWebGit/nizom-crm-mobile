import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cluster_groups_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';

final clusterGroupDetailProvider = FutureProvider.autoDispose
    .family<ClusterGroup, int>(
      (ref, id) => ref.watch(clusterGroupsRepositoryProvider).getById(id),
    );
