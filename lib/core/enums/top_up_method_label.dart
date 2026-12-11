import 'package:nizom_crm_mobile/core/enums/top_up_method.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// How the money was paid, in words, the same words as in the wallet history.
extension TopUpMethodLabel on TopUpMethod {
  String label(AppLocalizations l10n) => switch (this) {
    TopUpMethod.cash => l10n.paymentMethodCash,
    TopUpMethod.card => l10n.paymentMethodCard,
    TopUpMethod.online => l10n.paymentMethodMobile,
  };
}
