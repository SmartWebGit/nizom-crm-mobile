import 'package:nizom_crm_mobile/core/config/env.dart';

/// Small readers for `@JsonKey(fromJson: ...)` in the generated models: they keep the lenient
/// parsing the hand-written `fromJson` had (an empty string is "no value", a time loses its
/// seconds, a file path becomes a full URL).

/// A string with something in it, else `null` (`""` and `"  "` are "not set" on the backend).
String? nonEmptyString(Object? value) {
  if (value is! String) return null;
  return value.trim().isEmpty ? null : value;
}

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
