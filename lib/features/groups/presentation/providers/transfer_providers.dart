import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/utils/provider_retry.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/groups/data/transfer_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_pickers_provider.dart';

final transferPreviewProvider = FutureProvider.autoDispose
    .family<TransferPreview, TransferRequest>(
      (ref, request) => ref.watch(transferRepositoryProvider).preview(request),
      retry: noProviderRetry,
    );

/// Where the students of [sourceId] may go: not the source itself; a course group of the same branch,
/// not finished, and only of the same course (a cluster group only of the same cluster) unless the role may move
/// further — for the others the server answers 403.
final transferTargetsProvider = Provider.autoDispose
    .family<AsyncValue<List<NamedItem>>, ({TransferKind kind, int sourceId})>((
      ref,
      from,
    ) {
      final anywhere = can(
        ref.watch(currentRoleProvider),
        AppAction.transferOtherCourse,
      );
      switch (from.kind) {
        case TransferKind.group:
          return ref.watch(anyStatusGroupOptionsProvider).whenData((groups) {
            final source = groups
                .where((group) => group.id == from.sourceId)
                .firstOrNull;
            final courseId = source?.courseId;
            final centerId = source?.centerId;
            return [
              for (final group in groups)
                if (group.id != from.sourceId &&
                    group.status != GroupStatus.completed &&
                    (centerId == null || group.centerId == centerId) &&
                    (anywhere ||
                        courseId == null ||
                        group.courseId == courseId))
                  NamedItem(id: group.id, name: group.name),
            ];
          });
        case TransferKind.cohort:
          final AsyncValue<List<NamedItem>> all;
          if (anywhere) {
            all = ref.watch(cohortOptionsProvider);
          } else {
            final source = ref.watch(clusterGroupDetailProvider(from.sourceId));
            final clusterId = source.value?.clusterId;
            if (clusterId == null) {
              return source.whenData((_) => const <NamedItem>[]);
            }
            all = ref
                .watch(clusterCohortsProvider(clusterId))
                .whenData(
                  (page) => [
                    for (final cohort in page.data)
                      NamedItem(id: cohort.id, name: cohort.name),
                  ],
                );
          }
          return all.whenData(
            (cohorts) => [
              for (final cohort in cohorts)
                if (cohort.id != from.sourceId) cohort,
            ],
          );
      }
    });
