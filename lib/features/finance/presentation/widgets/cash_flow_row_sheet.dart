import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/show_sheet_with_history.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/money_link.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_actions.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_details_sheet.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/reverse_operation_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// Opens one line of the income or expenses: the sum, who, how, by whom and why, the receipt.
Future<void> showCashFlowRowSheet(BuildContext context, CashFlowRow row) {
  final type = row.auditEntityType;
  final id = row.auditEntityId;
  return showSheetWithHistory(
    context,
    record: type == null || id == null
        ? null
        : (entityType: type, entityId: id),
    title: row.fullName ?? cashFlowKindLabel(context.l10n, row),
    builder: (_) => CashFlowRowSheet(row: row),
  );
}

/// The body of [showCashFlowRowSheet]. The line leads to the card of its student, mentor or
/// employee and to the student's groups; a student's operation not cancelled yet can be cancelled
/// here (`transactions:reverse`).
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
      isCharge: row.operation == WalletOperation.monthlyCharge,
      onSubmit: ({required reason, required idempotencyKey}) =>
          actions.reverse(row, reason: reason, idempotencyKey: idempotencyKey),
    );
    if (done && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recipient = row.recipient;
    final cashier = row.cashierName;
    final reason = row.reversalReason;
    final mayReverse =
        row.canBeReversed &&
        can(ref.watch(currentRoleProvider), AppAction.transactionsReverse);

    return MoneyDetailsSheet(
      title: row.isReversal
          ? l10n.cashRowReversal
          : cashFlowKindLabel(l10n, row),
      subtitle: row.hasTime
          ? formatDateTime(row.createdAt)
          : formatDate(row.createdAt),
      amount: row.amount,
      cancelled: row.isReversed,
      facts: [
        // With a card the name stands on its row.
        if (recipient == null) ?row.fullName,
        ?row.paymentMethod?.label(l10n),
        if (cashier != null) l10n.walletCashier(cashier),
        ?row.note,
        if (row.isReversed)
          reason == null
              ? l10n.walletReversed
              : l10n.walletReversedBecause(reason)
        else if (row.isReversal)
          ?reason,
      ],
      links: [
        if (recipient != null)
          MoneyLink.person(
            l10n,
            recipient.type,
            id: recipient.id,
            name: row.fullName,
          ),
        // Where the student studies today, not what this money was for.
        for (final group in row.groups)
          MoneyLink.group(
            l10n,
            id: group.id,
            isCluster: group.isCluster,
            name: group.name,
            caption: l10n.cashStudentGroup,
          ),
      ],
      receiptCode: row.receiptCode,
      actions: [
        if (mayReverse)
          AppButton(
            label: l10n.reverseTitle,
            icon: LucideIcons.undo2,
            variant: AppButtonVariant.dangerOutline,
            locked: ref.watch(isReadOnlyProvider),
            onPressed: () => _reverse(context, ref),
          ),
      ],
      hasHistory: row.auditEntityType != null && row.auditEntityId != null,
    );
  }
}
