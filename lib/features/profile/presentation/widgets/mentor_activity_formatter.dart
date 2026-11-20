import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

class FormattedMentorActivity {
  const FormattedMentorActivity({
    required this.dayLabel,
    required this.title,
    this.description,
  });

  final String dayLabel;
  final String title;
  final String? description;
}

final _parentheticalIdPattern = RegExp(
  r'\(\s*ID\s*[:=]?\s*\d+\s*\)',
  caseSensitive: false,
  unicode: true,
);
final _inlineIdPattern = RegExp(
  r'(?<!\p{L})ID\s*[:=]?\s*\d+(?!\d)',
  caseSensitive: false,
  unicode: true,
);
final _keyValuePattern = RegExp(r'\b[a-zA-Z_][a-zA-Z0-9_]*\s*=');
final _snakeOrKebabPattern = RegExp(
  r'^[a-zA-Z][a-zA-Z0-9]*[_-][a-zA-Z0-9_-]+$',
);
final _camelOrPascalCodePattern = RegExp(
  r'^[A-Za-z][a-z0-9]+(?:[A-Z][A-Za-z0-9]*)+$',
);
final _upperCodePattern = RegExp(r'^[A-Z][A-Z0-9_]{2,}$');

bool _looksLikeServiceCode(String raw) {
  // `Оплата (ID=276)`: the parenthetical ID is cut out later, so it must not make the whole
  // text look like a `key=value` service string.
  final trimmed = raw.replaceAll(_parentheticalIdPattern, '').trim();
  if (trimmed.isEmpty) return true;
  if (_keyValuePattern.hasMatch(trimmed)) return true;
  if (trimmed.contains(RegExp(r'\s'))) return false;
  if (_snakeOrKebabPattern.hasMatch(trimmed)) return true;
  if (_camelOrPascalCodePattern.hasMatch(trimmed)) return true;
  if (trimmed != 'TJS' && _upperCodePattern.hasMatch(trimmed)) return true;
  return false;
}

bool _dependsOnRawEntityId(String raw, String sanitized) {
  final withoutParens = raw.replaceAll(_parentheticalIdPattern, '').trim();
  if (!_inlineIdPattern.hasMatch(withoutParens)) return false;
  final words = sanitized
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .length;
  // Unparenthesized `ID=276` or short stub like `"Урок ID=276"` cannot be shown meaningfully
  // without the ID itself.
  return words < 2 ||
      withoutParens.contains(RegExp(r'ID\s*=', caseSensitive: false));
}

String? _cleanDescription(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  if (_looksLikeServiceCode(trimmed)) return null;
  final sanitized = sanitizeBackendText(trimmed);
  if (sanitized.isEmpty) return null;
  if (_looksLikeServiceCode(sanitized)) return null;
  if (_dependsOnRawEntityId(trimmed, sanitized)) return null;
  return sanitized;
}

/// Formats mentor activities for `/profile`:
/// - sanitizes currency (`сомони` -> `TJS`) and parenthetical IDs,
/// - hides rows whose title cannot be rendered cleanly without raw IDs or internal codes,
/// - hides money events about students' wallets ([MentorActivityItem.isMoneyEvent]),
/// - groups dates via [formatDayGroup] (Dushanbe UTC+5),
/// - collapses duplicate rows of the same day,
/// - caps the visible feed at 3 rows.
List<FormattedMentorActivity> formatMentorActivities(
  AppLocalizations l10n,
  List<MentorActivityItem> activities,
) {
  final result = <FormattedMentorActivity>[];
  final seen = <String>{};

  for (final item in activities) {
    if (item.isMoneyEvent) continue;

    final rawTitle = item.title.trim();
    if (rawTitle.isEmpty || _looksLikeServiceCode(rawTitle)) continue;

    final cleanTitle = sanitizeBackendText(rawTitle);
    if (cleanTitle.isEmpty ||
        _looksLikeServiceCode(cleanTitle) ||
        _dependsOnRawEntityId(rawTitle, cleanTitle)) {
      continue;
    }

    final cleanDesc = _cleanDescription(item.description);
    final dayLabel = item.createdAt != null
        ? formatDayGroup(l10n, item.createdAt)
        : '';

    if (!seen.add('$dayLabel|$cleanTitle|${cleanDesc ?? ''}')) continue;

    result.add(
      FormattedMentorActivity(
        dayLabel: dayLabel,
        title: cleanTitle,
        description: cleanDesc,
      ),
    );
    if (result.length == 3) break;
  }

  return List.unmodifiable(result);
}
