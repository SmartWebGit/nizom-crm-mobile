import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// What a charge or a discount was for, in the app's language: "Month: November 2026 · English A1"
/// with the group or the cluster group it paid. `null` when the operation names neither.
String? walletLogMonthLine(AppLocalizations l10n, WalletLog log) {
  final month = log.chargedMonth;
  final group = log.groupName ?? log.clusterGroupName;
  final monthText = month == null
      ? null
      : l10n.walletForMonth(formatMonthYear(l10n, month.month, month.year));
  return [?monthText, ?group].join(' · ').nullIfEmpty;
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
