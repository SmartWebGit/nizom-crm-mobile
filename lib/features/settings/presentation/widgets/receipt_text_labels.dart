import 'package:nizom_crm_mobile/features/settings/domain/receipt_settings.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

extension ReceiptTextFieldLabel on ReceiptTextField {
  String label(AppLocalizations l10n) => switch (this) {
    ReceiptTextField.headerTitle => l10n.settingsReceiptHeader,
    ReceiptTextField.companyName => l10n.settingsReceiptCompany,
    ReceiptTextField.addressLine1 => l10n.settingsReceiptAddress1,
    ReceiptTextField.addressLine2 => l10n.settingsReceiptAddress2,
    ReceiptTextField.phoneNumber => l10n.settingsReceiptPhone,
    ReceiptTextField.taxNumber => l10n.settingsReceiptTaxNumber,
    ReceiptTextField.rma => l10n.settingsReceiptRma,
    ReceiptTextField.rsb => l10n.settingsReceiptRsb,
    ReceiptTextField.additionalInfo => l10n.settingsReceiptExtra,
    ReceiptTextField.cashierLabel => l10n.settingsReceiptCashier,
    ReceiptTextField.footerText => l10n.settingsReceiptFooter,
  };
}
