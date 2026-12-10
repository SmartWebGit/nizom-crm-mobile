import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_month.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_receipt_image.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_receipt_share_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// Opens one wallet operation: what, when, how and by whom, and its receipt with "Share".
Future<void> showWalletLogSheet(BuildContext context, WalletLog log) =>
    showAppSheet<void>(context, builder: (_) => WalletLogDetails(log: log));

/// The body of [showWalletLogSheet]: the signed sum, the operation's facts line by line, and the
/// cash desk's receipt when the operation has one.
class WalletLogDetails extends StatelessWidget {
  const WalletLogDetails({super.key, required this.log});

  final WalletLog log;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final income = log.amount > 0;
    final sign = income ? '+' : (log.amount < 0 ? '−' : '');
    final method = log.paymentMethod?.label(l10n);
    final cashier = log.cashierName;
    final reason = log.reversalReason;
    final code = log.receiptCode;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final facts = [
      ?walletLogMonthLine(l10n, log),
      ?method,
      if (cashier != null) l10n.walletCashier(cashier),
      if (log.isReversed)
        reason == null
            ? l10n.walletReversed
            : l10n.walletReversedBecause(reason)
      else if (log.operation == WalletOperation.reversal)
        ?reason,
    ];

    return AppSheetFrame(
      title: log.operation.label(l10n) ?? log.type ?? l10n.walletOperationOther,
      subtitle: formatDateTime(log.createdAt),
      footer: code == null ? null : WalletReceiptShareButton(code: code),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$sign${formatTjs(log.amount.abs())}',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: log.isReversed
                  ? theme.colorScheme.onSurfaceVariant
                  : (income ? colors.soft(AppTone.success).foreground : null),
              decoration: log.isReversed ? TextDecoration.lineThrough : null,
            ),
          ),
          for (final fact in facts) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(fact, style: muted),
          ],
          if (code != null) ...[
            const SizedBox(height: AppSpacing.s4),
            SectionDivider(label: l10n.studentOnlineReceipt),
            WalletReceiptImage(code: code),
          ],
        ],
      ),
    );
  }
}
