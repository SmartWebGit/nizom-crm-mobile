import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_actions.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_amount.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/reverse_operation_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// Opens one line of the income or expenses: the sum, who, how, by whom and why.
Future<void> showCashFlowRowSheet(BuildContext context, CashFlowRow row) =>
    showAppSheet<void>(context, builder: (_) => CashFlowRowSheet(row: row));

/// The body of [showCashFlowRowSheet]. A student's line leads to their card, and one not
/// cancelled yet can be cancelled here (`transactions:reverse`).
class CashFlowRowSheet extends ConsumerWidget {
  const CashFlowRowSheet({super.key, required this.row});

  final CashFlowRow row;

  Future<void> _reverse(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final actions = ref.read(financeActionsProvider);
    final done = await ReverseOperationSheet.show(
      context,
      operation:
          '${cashFlowKindLabel(l10n, row)} · ${formatTjs(row.amount.abs())}',
      onSubmit: ({required reason, required idempotencyKey}) =>
          actions.reverse(row, reason: reason, idempotencyKey: idempotencyKey),
    );
    if (done && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final studentId = row.studentId;
    final mayReverse =
        row.canBeReversed &&
        can(ref.watch(currentRoleProvider), AppAction.transactionsReverse);
    final cashier = row.cashierName;
    final reason = row.reversalReason;
    final facts = [
      ?row.fullName,
      ?row.paymentMethod?.label(l10n),
      if (cashier != null) l10n.walletCashier(cashier),
      if (row.groupNames.isNotEmpty) row.groupNames.join(', '),
      ?row.note,
      if (row.isReversed)
        reason == null
            ? l10n.walletReversed
            : l10n.walletReversedBecause(reason)
      else if (row.isReversal)
        ?reason,
    ];

    return AppSheetFrame(
      title: row.isReversal
          ? l10n.cashRowReversal
          : cashFlowKindLabel(l10n, row),
      subtitle: row.hasTime
          ? formatDateTime(row.createdAt)
          : formatDate(row.createdAt),
      footer: studentId == null && !mayReverse
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (studentId != null)
                  AppButton(
                    label: l10n.cashOpenStudent,
                    icon: LucideIcons.user,
                    variant: AppButtonVariant.outline,
                    onPressed: () {
                      final router = GoRouter.of(context);
                      Navigator.of(context).pop();
                      router.push(AppRoutes.studentCard(studentId));
                    },
                  ),
                if (studentId != null && mayReverse)
                  const SizedBox(height: AppSpacing.s2),
                if (mayReverse)
                  AppButton(
                    label: l10n.reverseTitle,
                    icon: LucideIcons.undo2,
                    variant: AppButtonVariant.dangerOutline,
                    locked: ref.watch(isReadOnlyProvider),
                    onPressed: () => _reverse(context, ref),
                  ),
              ],
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CashFlowAmount(
            amount: row.amount,
            cancelled: row.isReversed,
            large: true,
          ),
          for (final fact in facts) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(fact, style: muted),
          ],
        ],
      ),
    );
  }
}
