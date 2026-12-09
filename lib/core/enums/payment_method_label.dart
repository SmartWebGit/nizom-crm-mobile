import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// How a payment was made, in words. A new method is added here and nowhere else.
extension PaymentMethodLabel on PaymentMethod {
  String label(AppLocalizations l10n) => switch (this) {
    PaymentMethod.cash => l10n.paymentMethodCash,
    PaymentMethod.card => l10n.paymentMethodCard,
    PaymentMethod.bankTransfer => l10n.paymentMethodBankTransfer,
    PaymentMethod.mobile => l10n.paymentMethodMobile,
    PaymentMethod.other => l10n.paymentMethodOther,
  };
}
