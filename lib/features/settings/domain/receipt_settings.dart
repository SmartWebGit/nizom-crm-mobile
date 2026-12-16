import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// What the branch's receipt says (`GET/PUT /api/Center/receipt-settings`). An empty text takes
/// the default or the branch card's value on the server.
class ReceiptSettings {
  const ReceiptSettings({
    this.texts = const {},
    this.paperWidthMm = defaultPaper,
    this.isEnabled = true,
  });

  factory ReceiptSettings.fromJson(Map<String, dynamic> json) =>
      ReceiptSettings(
        texts: {
          for (final field in ReceiptTextField.values)
            field: nonEmptyString(json[field.key]) ?? '',
        },
        paperWidthMm: paperWidths.contains(looseInt(json['paperWidthMm']))
            ? looseInt(json['paperWidthMm'])!
            : defaultPaper,
        isEnabled: json['isEnabled'] != false,
      );

  static const paperWidths = [58, 80];
  static const defaultPaper = 80;

  final Map<ReceiptTextField, String> texts;
  final int paperWidthMm;

  /// Off — receipts are not queued for printing.
  final bool isEnabled;

  String text(ReceiptTextField field) => texts[field] ?? '';

  /// The body of the save and of the preview; an empty text goes as `null`.
  Map<String, dynamic> toJson() => {
    for (final field in ReceiptTextField.values)
      field.key: text(field).trim().isEmpty ? null : text(field).trim(),
    'paperWidthMm': paperWidthMm,
    'isEnabled': isEnabled,
  };
}

/// The text fields of the receipt, in the order of the form.
enum ReceiptTextField {
  headerTitle('headerTitle'),
  companyName('companyName'),
  addressLine1('addressLine1'),
  addressLine2('addressLine2'),
  phoneNumber('phoneNumber'),
  taxNumber('taxNumber'),
  rma('rma'),
  rsb('rsb'),
  additionalInfo('additionalInfo'),
  cashierLabel('cashierLabel'),
  footerText('footerText');

  const ReceiptTextField(this.key);

  final String key;
}
