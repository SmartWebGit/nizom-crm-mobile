import 'package:nizom_crm_mobile/core/config/env.dart';

/// Small readers for `@JsonKey(fromJson: ...)` in the generated models: they keep the lenient
/// parsing the hand-written `fromJson` had (an empty string is "no value", a time loses its
/// seconds, a file path becomes a full URL).

/// A string with something in it, trimmed; else `null` (`""` and `"  "` are "not set" on the
/// backend).
String? nonEmptyString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// A trimmed string; `''` when the field is missing or not a string.
String trimmedString(Object? value) => value is String ? value.trim() : '';

/// `18:00:00` -> `18:00`; `''` for a missing time.
String shortTime(Object? value) {
  if (value is! String) return '';
  return value.length >= 5 ? value.substring(0, 5) : value;
}

/// A file path from the API (`/uploads/...`) as a URL the app can load; `null` when there is none.
String? fileUrl(Object? value) => Env.fileUrl(nonEmptyString(value));

/// The JSON object at [value], or `null` when the field is missing or not an object.
Map<String, dynamic>? jsonObject(Object? value) =>
    value is Map<String, dynamic> ? value : null;

/// For `@JsonKey(readValue: objectList)` on a `List<Model>` field: the objects of the list at
/// `json[key]`, anything else in it skipped; `null` (the field's default) when it is not a list.
Object? objectList(Map<dynamic, dynamic> json, String key) {
  final value = json[key];
  return value is List
      ? value.whereType<Map<String, dynamic>>().toList()
      : null;
}

/// An id that may come as a number or as a string (`"9031"`, as in push `data` and `extra`);
/// `null` for anything else.
int? looseInt(Object? value) => switch (value) {
  num() => value.toInt(),
  String() => int.tryParse(value.trim()),
  _ => null,
};

/// An amount that may come as a number or as a string (`"100.00"`); `null` for anything else.
num? looseNum(Object? value) => switch (value) {
  num() => value,
  String() => num.tryParse(value.trim()),
  _ => null,
};
