import 'package:flutter/services.dart';

/// A sum in a text field, the way people type it on a phone: spaces between thousands, a comma
/// or a dot before the fraction. [AmountInputFormatter] puts the spaces in while typing (`1500000`
/// reads `1 500 000`), [parseAmountInput] reads the text back, [formatAmountInput] fills a field
/// with a known sum.
///
/// A plain space separates thousands here, not the non-breaking one of `formatTjs`: the field is
/// one line and never wraps, and a plain space survives copy and paste.
const String _thousands = ' ';

/// Groups the whole part of [digits] by three from the right: `1500000` -> `1 500 000`.
String _group(String digits) =>
    digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => _thousands);

/// The typed sum, or `null` when the text is not one: `1 500`, `250,5`, `250.50`, `.5`.
num? parseAmountInput(String raw) {
  final text = raw.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  if (!RegExp(r'^(\d+(\.\d*)?|\.\d+)$').hasMatch(text)) return null;
  return num.parse(
    text.endsWith('.') ? text.substring(0, text.length - 1) : text,
  );
}

/// [value] as a sum field shows it: `1 500`, `1 500,5` (no trailing zeros, a comma before the
/// fraction).
String formatAmountInput(num value) {
  if (value % 1 == 0) return _group(value.toInt().toString());
  final parts = value.toString().split('.');
  // A tiny or huge double prints with an exponent (`1e-7`): leave it as Dart wrote it.
  if (parts.length != 2) return value.toString();
  return '${_group(parts[0])},${parts[1]}';
}

/// Keeps a sum field readable while typing: only digits and one decimal separator (`,` or `.`, as
/// typed) get in, and the whole part is grouped by thousands. The caret stays after the same digit;
/// deleting a space deletes the digit before it.
class AmountInputFormatter extends TextInputFormatter {
  const AmountInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text;
    var caret = newValue.selection.isValid
        ? newValue.selection.extentOffset
        : text.length;

    // Backspace right after a group space: take the digit before it, as the person meant.
    final removed = oldValue.text.length - text.length;
    if (removed == 1 &&
        caret > 0 &&
        caret < oldValue.text.length &&
        oldValue.text[caret] == _thousands &&
        text ==
            oldValue.text.substring(0, caret) +
                oldValue.text.substring(caret + 1)) {
      text = text.substring(0, caret - 1) + text.substring(caret);
      caret--;
    }

    // Only digits and the first separator; count what stays before the caret.
    final clean = StringBuffer();
    var separator = false;
    var keptBeforeCaret = 0;
    for (var i = 0; i < text.length; i++) {
      final char = text[i];
      final digit = char.codeUnitAt(0) >= 0x30 && char.codeUnitAt(0) <= 0x39;
      final isSeparator = (char == ',' || char == '.') && !separator;
      if (!digit && !isSeparator) continue;
      if (isSeparator) separator = true;
      clean.write(char);
      if (i < caret) keptBeforeCaret++;
    }

    final plain = clean.toString();
    final cut = plain.indexOf(RegExp('[.,]'));
    final whole = cut < 0 ? plain : plain.substring(0, cut);
    final rest = cut < 0 ? '' : plain.substring(cut);
    final result = _group(whole) + rest;

    var offset = 0;
    for (var kept = 0; offset < result.length && kept < keptBeforeCaret;) {
      if (result[offset] != _thousands) kept++;
      offset++;
    }
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
