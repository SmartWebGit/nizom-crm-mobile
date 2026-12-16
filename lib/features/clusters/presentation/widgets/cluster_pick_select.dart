import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// A cluster of the branch to pick: the filter of the staff's cluster groups ([clearLabel] gives
/// "All clusters") and the cluster of a new cluster group.
class ClusterPickSelect extends ConsumerWidget {
  const ClusterPickSelect({
    super.key,
    required this.value,
    required this.onChanged,
    this.clearLabel,
    this.errorText,
    this.enabled = true,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final String? clearLabel;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final clusters =
        ref.watch(clusterOptionsProvider).value ?? const <NamedItem>[];
    return AppSelect<int>(
      label: l10n.clustersFilterCluster,
      labelAbove: true,
      hint: clearLabel ?? l10n.groupFormPick,
      clearLabel: clearLabel,
      enabled: enabled,
      errorText: errorText,
      options: [
        for (final cluster in clusters)
          AppSelectOption(value: cluster.id, label: cluster.name),
      ],
      value: value,
      onChanged: onChanged,
    );
  }
}
