import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/activation_preview_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_actions.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/activation_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// "Start the group": how many students pay now and the first period's question of
/// [ActivationSheet]. A cluster's subgroup is a group of its own and starts the same way.
abstract final class GroupActivateSheet {
  /// [onEditBillingStart] opens the billing start form; `null` when the person may not change it.
  static Future<void> show(
    BuildContext context,
    Group group, {
    VoidCallback? onEditBillingStart,
  }) => _show(
    context,
    groupId: group.id,
    name: group.name,
    onEditBillingStart: onEditBillingStart,
  );

  /// [onActivated] reloads the screen it was started from: the subgroup lives in its cluster
  /// group's data.
  static Future<void> showSubgroup(
    BuildContext context, {
    required int groupId,
    required String title,
    required VoidCallback onActivated,
  }) => _show(context, groupId: groupId, name: title, onActivated: onActivated);

  static Future<void> _show(
    BuildContext context, {
    required int groupId,
    required String name,
    VoidCallback? onActivated,
    VoidCallback? onEditBillingStart,
  }) {
    final l10n = context.l10n;

    Future<void> activate(
      WidgetRef ref,
      ScaffoldMessengerState messenger,
      FirstPeriod? firstPeriod,
    ) async {
      final charged = await ref
          .read(groupActionsProvider)
          .activate(groupId, firstPeriod: firstPeriod);
      onActivated?.call();
      if (charged) {
        messenger.showSuccess(l10n.groupActivated);
      } else {
        messenger.showWarning(l10n.groupActivatedChargeLater);
      }
    }

    return showAppSheet<bool>(
      context,
      guarded: true,
      builder: (_) => ActivationSheet(
        name: name,
        preview: activationPreviewProvider(groupId),
        message: (preview) => l10n.groupActivateMessage(preview.studentCount),
        activate: activate,
        onEditBillingStart: onEditBillingStart,
      ),
    );
  }
}
