import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// What a charge or a discount was for, in the app's language: "Month: November 2026", with the
/// cluster when the operation names one. `null` when the server's note has no month and there is no
/// cluster: the note itself is never shown.
String? walletLogMonthLine(AppLocalizations l10n, WalletLog log) {
  final month = log.noteMonth;
  final cluster = log.clusterGroupName;
  final monthText = month == null
      ? null
      : l10n.walletForMonth(formatMonthYear(l10n, month.month, month.year));
  return [?monthText, ?cluster].join(' · ').nullIfEmpty;
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
