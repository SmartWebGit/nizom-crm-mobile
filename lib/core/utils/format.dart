/// Money as the web shows it: `1 234 TJS`, `1 234,5 TJS`. Its spaces do not break: a sum never
/// leaves its currency on the next line.
String formatTjs(num value) => '${formatAmount(value)}\u00A0TJS';

/// A sum that says which way the money went: `+1 200 TJS`, `−300 TJS`, `0 TJS`.
String formatSignedTjs(num value) {
  final sign = switch (value) {
    > 0 => '+',
    < 0 => '−',
    _ => '',
  };
  return '$sign${formatTjs(value.abs())}';
}

/// A sum without the currency, for places too narrow for it (the scale of a chart): `1 234`,
/// `1 234,5`. A non-breaking space stands between thousands, so a number never wraps in the middle.
String formatAmount(num value) {
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final integer = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '\u00A0',
  );
  final fraction = parts[1].replaceFirst(RegExp(r'0+$'), '');
  final number = fraction.isEmpty ? integer : '$integer,$fraction';
  final sign = value < 0 ? '-' : '';
  return '$sign$number';
}

/// Compact amount for tight chart Y-axis ticks (`150k`, `1,5M`), falling back to [formatAmount]
/// below 1 000.
String formatCompactAmount(num value) {
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  if (abs >= 1000000) {
    final m = abs / 1000000;
    final formatted = m % 1 == 0
        ? m.toInt().toString()
        : m.toStringAsFixed(1).replaceFirst('.', ',');
    return '$sign${formatted}M';
  }
  if (abs >= 10000) {
    final k = abs / 1000;
    final formatted = k % 1 == 0
        ? k.toInt().toString()
        : k.toStringAsFixed(1).replaceFirst('.', ',');
    return '$sign${formatted}k';
  }
  return formatAmount(value);
}

/// A grade or a sum of points: `8`, `7.5`. A whole number has no fraction.
String formatScore(num value) =>
    value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);

/// A share: `88 %`, `88,8 %`. The space is a non-breaking one, the comma as in [formatAmount].
String formatPercent(num value) =>
    '${formatScore(value).replaceFirst('.', ',')}\u00A0%';

/// The text of a score field: empty for no grade and for 0, so the field stays blank.
String formatScoreField(num? value) =>
    value == null || value <= 0 ? '' : formatScore(value);

/// Formats phone numbers consistently (`+992 93 123 45 67`). Masked values (`+99********04`) stay intact.
String formatPhone(String? raw) {
  if (raw == null) return '';
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.contains('*')) return trimmed;

  final digits = trimmed.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 12 && digits.startsWith('992')) {
    return '+992 ${digits.substring(3, 5)} ${digits.substring(5, 8)} ${digits.substring(8, 10)} ${digits.substring(10, 12)}';
  }
  if (digits.length == 9) {
    return '+992 ${digits.substring(0, 2)} ${digits.substring(2, 5)} ${digits.substring(5, 7)} ${digits.substring(7, 9)}';
  }
  if (digits.length == 11 && digits.startsWith('7')) {
    return '+7 ${digits.substring(1, 4)} ${digits.substring(4, 7)} ${digits.substring(7, 9)} ${digits.substring(9, 11)}';
  }
  if (digits.length >= 6) {
    final prefix = trimmed.startsWith('+') ? '+' : '';
    final groups = <String>[];
    var index = 0;
    while (index < digits.length) {
      final end = (index + 3 <= digits.length) ? index + 3 : digits.length;
      groups.add(digits.substring(index, end));
      index = end;
    }
    return '$prefix${groups.join(' ')}';
  }
  return trimmed;
}

/// Dense-row person name (`Шарипов Рустам` -> `Шарипов Р.`). Matches the journal convention.
String formatShortName(String? fullName) {
  if (fullName == null) return '';
  final parts = fullName
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '';
  if (parts.length == 1) return parts[0];
  return '${parts[0]} ${parts[1].substring(0, 1).toUpperCase()}.';
}

/// Short names of people listed together (the students of one lesson), in the same order. Two
/// people who would get the same short name (`Мадина К.` for Каримова and Курбонова) keep their
/// full names, so the mentor never marks the wrong one.
List<String> formatShortNamesDistinct(List<String?> fullNames) {
  final short = [for (final name in fullNames) formatShortName(name)];
  final counts = <String, int>{};
  for (final name in short) {
    counts[name] = (counts[name] ?? 0) + 1;
  }
  return [
    for (final (index, name) in short.indexed)
      (counts[name] ?? 0) > 1
          ? (fullNames[index] ?? '').trim().split(RegExp(r'\s+')).join(' ')
          : name,
  ];
}

/// Removes raw backend artifacts from feed descriptions (`сомони` -> `TJS`, strips internal IDs).
String sanitizeBackendText(String? raw) {
  if (raw == null) return '';
  var result = raw.trim();
  if (result.isEmpty) return '';

  // Replace "<amount> сомони|сомонӣ|сом|somoni" with formatted TJS.
  result = result.replaceAllMapped(
    RegExp(
      r'(\d[\d\s,.]*)\s*(?:сомони|сомонӣ|сом|somoni)(?!\p{L})',
      caseSensitive: false,
      unicode: true,
    ),
    (match) {
      final numericRaw = match
          .group(1)!
          .replaceAll(RegExp(r'[\s\u00A0]'), '')
          .replaceAll(',', '.');
      final amount = num.tryParse(numericRaw);
      if (amount == null) return '${match.group(1)!.trim()} TJS';
      return formatTjs(amount);
    },
  );
  // Standalone currency word without a preceding number.
  result = result.replaceAll(
    RegExp(
      r'(?<!\p{L})(?:сомони|сомонӣ|сом|somoni)(?!\p{L})',
      caseSensitive: false,
      unicode: true,
    ),
    'TJS',
  );
  // Strip parenthesized or inline internal entity IDs such as `(ID: 42)`, `ID=276`, or `ID 42`.
  result = result.replaceAll(
    RegExp(r'\(\s*ID\s*[:=]?\s*\d+\s*\)', caseSensitive: false, unicode: true),
    '',
  );
  result = result.replaceAll(
    RegExp(
      r'(?<!\p{L})ID\s*[:=]?\s*\d+(?!\d)',
      caseSensitive: false,
      unicode: true,
    ),
    '',
  );
  result = result.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
  result = result.replaceAll(RegExp(r'^[\s·,;:\-—]+|[\s·,;:\-—]+$'), '').trim();
  return result;
}
