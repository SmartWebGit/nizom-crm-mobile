import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_amount.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One line of the income or expenses: who or what, the kind, when and how it was paid, and the
/// signed sum; a cancelled one is struck through, a cancellation says so.
class CashFlowRowTile extends StatelessWidget {
  const CashFlowRowTile({super.key, required this.row, this.onTap});

  final CashFlowRow row;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = cashFlowKindLabel(l10n, row);
    final when = row.hasTime
        ? formatDateTime(row.createdAt)
        : formatDate(row.createdAt);
    final tone = context.appColors.soft(
      !row.isReversed && row.amount > 0 ? AppTone.success : AppTone.neutral,
    );
    return AppTile(
      title: row.fullName ?? kind,
      subtitle: [
        if (row.isReversal)
          l10n.cashRowReversal
        else if (row.fullName != null)
          kind,
        when,
        ?row.paymentMethod?.label(l10n),
        if (row.isReversed) l10n.walletReversed,
      ].join(' · '),
      leading: AppIconSquare(
        icon: cashFlowKindIcon(row),
        background: tone.background,
        foreground: tone.foreground,
      ),
      trailing: CashFlowAmount(amount: row.amount, cancelled: row.isReversed),
      onTap: onTap,
    );
  }
}
