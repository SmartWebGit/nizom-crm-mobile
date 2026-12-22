import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/transfer_providers.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// The group the students go to. One student is not offered a course group they are already in;
/// for several the server says who is there.
class TransferTargetSelect extends ConsumerWidget {
  const TransferTargetSelect({
    super.key,
    required this.kind,
    required this.sourceId,
    required this.studentIds,
    required this.value,
    required this.onChanged,
    required this.missing,
    this.enabled = true,
  });

  final TransferKind kind;
  final int sourceId;
  final List<int> studentIds;
  final int? value;
  final ValueChanged<int?> onChanged;

  /// "Move" was pressed with no group picked.
  final bool missing;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final targets = ref.watch(
      transferTargetsProvider((kind: kind, sourceId: sourceId)),
    );
    final isGroup = kind == TransferKind.group;
    final joined = {
      if (isGroup && studentIds.length == 1)
        for (final membership
            in ref
                    .watch(studentGroupsOverviewProvider(studentIds.single))
                    .value ??
                const <StudentGroupOverviewItem>[])
          if (membership.isActiveMembership && !membership.isCluster)
            membership.groupId,
    };
    final noOthers = !isGroup && (targets.value?.isEmpty ?? false);

    return AppSelect<int>(
      label: isGroup ? l10n.groupTransferTarget : l10n.clustersTransferTarget,
      labelAbove: true,
      hint: targets.isLoading
          ? l10n.loadingLabel
          : (noOthers ? l10n.clustersTransferNoOther : l10n.groupFormPick),
      enabled: enabled && targets.hasValue,
      errorText: missing
          ? l10n.groupTransferMissing
          : targets.hasError
          ? errorMessage(l10n, targets.error!)
          : null,
      options: [
        for (final option in targets.value ?? const <NamedItem>[])
          if (!joined.contains(option.id))
            AppSelectOption(value: option.id, label: option.name),
      ],
      value: value,
      onChanged: onChanged,
    );
  }
}
