import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_amount.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_correction_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_adjustment_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_reason_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

enum _AdjustmentAction { edit, delete }

/// A bonus, a fine, an advance, a carried debt or a line of one's own in a record: what, why, by
/// whom and the signed sum. A tap opens what the server still allows, to change or to delete it.
class SalaryAdjustmentTile extends ConsumerWidget {
  const SalaryAdjustmentTile({super.key, required this.adjustment});

  final PayrollAdjustment adjustment;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    if (ref.read(isReadOnlyProvider)) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    final action = await showAppMenu<_AdjustmentAction>(
      context,
      items: [
        if (adjustment.canEdit)
          AppMenuItem(
            value: _AdjustmentAction.edit,
            label: l10n.salaryAdjustmentEdit,
            icon: LucideIcons.pencil,
          ),
        if (adjustment.canDelete)
          AppMenuItem(
            value: _AdjustmentAction.delete,
            label: l10n.salaryAdjustmentDelete,
            icon: LucideIcons.trash2,
            danger: true,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _AdjustmentAction.edit:
        await SalaryAdjustmentSheet.edit(context, adjustment);
      case _AdjustmentAction.delete:
        await _delete(context, ref);
    }
  }

  /// Says what else goes with it: the cash expense of an advance, the other month of a debt.
  Future<void> _delete(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actions = ref.read(salaryCorrectionActionsProvider);
    return SalaryReasonSheet.show(
      context,
      title: l10n.salaryAdjustmentDelete,
      message: switch (adjustment.type) {
        PayrollAdjustmentType.advance => l10n.salaryAdvanceDeleteMessage,
        PayrollAdjustmentType.debtCarriedIn ||
        PayrollAdjustmentType.debtCarriedOut => l10n.salaryDebtDeleteMessage,
        _ => l10n.salaryAdjustmentDeleteMessage,
      },
      submitLabel: l10n.salaryAdjustmentDelete,
      done: l10n.salaryAdjustmentDeleted,
      danger: true,
      onSubmit: (reason) => actions.delete(adjustment, reason),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final createdAt = adjustment.createdAt;
    final subtitle = [
      ?adjustment.reason,
      [
        if (adjustment.sourcePeriod case final period?)
          l10n.salaryAdjustmentFor(period),
        ?adjustment.createdBy,
        if (createdAt != null) formatDate(createdAt),
      ].join(' · '),
    ].where((line) => line.isNotEmpty).join('\n');
    final canChange =
        (adjustment.canEdit || adjustment.canDelete) &&
        can(ref.watch(currentRoleProvider), AppAction.financeSalaryAdjust);
    return AppTile(
      title: adjustment.title ?? adjustment.type.label(l10n),
      titleMaxLines: 2,
      subtitle: subtitle.isEmpty ? null : subtitle,
      subtitleMaxLines: 4,
      trailing: CashFlowAmount(amount: adjustment.signedAmount),
      onTap: canChange ? () => _open(context, ref) : null,
    );
  }
}
