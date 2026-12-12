/// What is wrong with the typed sum of a top-up, for the hint under the field.
enum TopUpAmountProblem {
  empty,
  notANumber,
  notPositive,
  tooManyDecimals,
  tooLarge,
}

/// The most one top-up takes (`nizom-docs/api/wallet.md` §1, `TOPUP_AMOUNT_TOO_LARGE`): a bigger
/// payment goes as several top-ups.
const num topUpMaxAmount = 50000;

/// Reads the sum the way people type it on a phone: `250`, `250.5`, `250,50`, spaces between
/// thousands. `null` when it is not a sum.
num? parseTopUpAmount(String raw) {
  final text = raw.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(text)) return null;
  return num.parse(text);
}

/// What stops the server from taking [raw] (`validation.md` §3.1), or `null` when it is fine.
/// [max] is the most the operation takes: a top-up's limit by default, the balance for a refund.
TopUpAmountProblem? topUpAmountProblem(String raw, {num max = topUpMaxAmount}) {
  final text = raw.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  if (text.isEmpty) return TopUpAmountProblem.empty;
  final amount = parseTopUpAmount(text);
  if (amount == null) return TopUpAmountProblem.notANumber;
  if (amount <= 0) return TopUpAmountProblem.notPositive;
  final dot = text.indexOf('.');
  if (dot >= 0 && text.length - dot - 1 > 2) {
    return TopUpAmountProblem.tooManyDecimals;
  }
  if (amount > max) return TopUpAmountProblem.tooLarge;
  return null;
}

/// [value] as typed into the sum field: `450`, `450,5` (two decimals at most, no thousands).
String topUpAmountText(num value) {
  final fixed = value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  return fixed.replaceAll('.', ',');
}
