import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_draft_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Add subgroup" under a cluster group's subgroups (staff): a subject of the cluster's menu that
/// no subgroup takes yet, with its mentor, time and dates.
class CohortAddSubgroupButton extends ConsumerWidget {
  const CohortAddSubgroupButton({super.key, required this.cohort});

  final ClusterGroup cohort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cluster = ref.watch(clusterDetailProvider(cohort.clusterId)).value;
    final taken = {for (final subgroup in cohort.subgroups) subgroup.subjectId};
    final free = [
      for (final subject in cluster?.subjects ?? const <ClusterSubject>[])
        if (!taken.contains(subject.subjectId)) subject,
    ];

    return AppButton(
      label: context.l10n.clustersSubgroupAdd,
      icon: LucideIcons.plus,
      variant: AppButtonVariant.outline,
      size: AppButtonSize.medium,
      locked: ref.watch(isReadOnlyProvider),
      onPressed: cluster == null
          ? null
          : () => SubgroupDraftSheet.show(
              context,
              subjects: free,
              cohortId: cohort.id,
              termStart: cohort.startDate,
              termEnd: cohort.endDate,
            ),
    );
  }
}
