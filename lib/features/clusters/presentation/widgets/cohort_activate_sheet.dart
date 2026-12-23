import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_activated_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/activation_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// "Launch the group" for a whole cluster group: the question about the first period of
/// [ActivationSheet], then the server's account of it (how many subgroups began, who was charged).
abstract final class CohortActivateSheet {
  /// [onEditBillingStart] opens the billing start form; `null` when the person may not change it.
  static Future<void> show(
    BuildContext context,
    ClusterGroup cohort, {
    VoidCallback? onEditBillingStart,
  }) async {
    final l10n = context.l10n;
    String? account;

    Future<void> activate(
      WidgetRef ref,
      ScaffoldMessengerState messenger,
      FirstPeriod? firstPeriod,
    ) async {
      account = await ref
          .read(cohortActionsProvider)
          .activate(cohort, firstPeriod: firstPeriod);
      if (account == null) messenger.showSuccess(l10n.clustersCohortActivated);
    }

    await showAppSheet<bool>(
      context,
      guarded: true,
      builder: (_) => ActivationSheet(
        name: cohort.name,
        preview: cohortActivationPreviewProvider(cohort.id),
        message: (_) => l10n.clustersCohortActivateMessage,
        activate: activate,
        onEditBillingStart: onEditBillingStart,
      ),
    );
    final text = account;
    if (text == null || !context.mounted) return;
    await CohortActivatedSheet.show(context, name: cohort.name, account: text);
  }
}
