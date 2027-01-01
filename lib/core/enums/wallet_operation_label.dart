import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show IconData;
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Caption and icon of a wallet operation. A new kind is added here and nowhere else.
extension WalletOperationLabel on WalletOperation {
  /// `null` for [WalletOperation.other]: the row shows the server's own caption.
  String? label(AppLocalizations l10n) => switch (this) {
    WalletOperation.topUp => l10n.walletOperationTopUp,
    WalletOperation.withdraw => l10n.walletOperationWithdraw,
    WalletOperation.monthlyCharge => l10n.walletOperationMonthlyCharge,
    WalletOperation.discount => l10n.walletOperationDiscount,
    WalletOperation.adjustment ||
    WalletOperation.balanceClamp => l10n.walletOperationAdjustment,
    WalletOperation.reversal => l10n.walletOperationReversal,
    WalletOperation.other => null,
  };

  IconData get icon => switch (this) {
    WalletOperation.topUp => LucideIcons.arrowDownToLine,
    WalletOperation.withdraw => LucideIcons.arrowUpFromLine,
    WalletOperation.monthlyCharge => LucideIcons.graduationCap,
    WalletOperation.discount => LucideIcons.percent,
    WalletOperation.adjustment ||
    WalletOperation.balanceClamp => LucideIcons.slidersHorizontal,
    WalletOperation.reversal => LucideIcons.undo2,
    WalletOperation.other => LucideIcons.wallet,
  };
}
