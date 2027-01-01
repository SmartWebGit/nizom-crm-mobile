import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Dushanbe timezone offset is UTC+5 constant (no DST), matching the backend convention.
const Duration dushanbeOffset = Duration(hours: 5);

/// Converts a [DateTime] to Dushanbe local wall-clock time (UTC+5).
DateTime toDushanbe(DateTime dt) {
  final utc = dt.isUtc ? dt : dt.toUtc();
  final shifted = utc.add(dushanbeOffset);
  return DateTime(
    shifted.year,
    shifted.month,
    shifted.day,
    shifted.hour,
    shifted.minute,
    shifted.second,
    shifted.millisecond,
    shifted.microsecond,
  );
}

/// The wall-clock time in Dushanbe right now. Use it, not `DateTime.now()`, for "now" and "today"
/// on screen: the phone may be set to another zone.
DateTime dushanbeNow() => toDushanbe(DateTime.now());

/// The backend is migrating DateTime -> DateOnly, so a date may arrive as a [DateTime],
/// an ISO datetime with/without timezone, `YYYY-MM-DD`, or `DD-MM-YYYY` / `DD.MM.YYYY`.
/// Date-only strings are NOT shifted by timezone. ISO strings with 'Z' or offset are shifted to UTC+5.
DateTime? parseDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) {
    return value.isUtc ? toDushanbe(value) : value;
  }
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;

  // Day-first date-only: DD-MM-YYYY or DD.MM.YYYY
  final dayFirst = RegExp(r'^(\d{2})[-.](\d{2})[-.](\d{4})$')
      .firstMatch(trimmed);
  if (dayFirst != null) {
    final day = int.parse(dayFirst.group(1)!);
    final month = int.parse(dayFirst.group(2)!);
    final year = int.parse(dayFirst.group(3)!);
    final date = DateTime(year, month, day);
    return date.month == month && date.day == day ? date : null;
  }

  // ISO date-only: YYYY-MM-DD
  final yearFirst = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(trimmed);
  if (yearFirst != null) {
    final year = int.parse(yearFirst.group(1)!);
    final month = int.parse(yearFirst.group(2)!);
    final day = int.parse(yearFirst.group(3)!);
    final date = DateTime(year, month, day);
    return date.month == month && date.day == day ? date : null;
  }

  final parsed = DateTime.tryParse(trimmed);
  if (parsed == null) return null;
  return parsed.isUtc ? toDushanbe(parsed) : parsed;
}

/// The calendar day of an API date, at midnight. A lesson day comes as `2026-11-03T00:00:00Z`, which
/// [parseDate] shows as 05:00 in Dushanbe: days that are compared or kept in a set go through here.
DateTime? parseDay(Object? value) => switch (parseDate(value)) {
  final date? => DateTime(date.year, date.month, date.day),
  null => null,
};

/// An exact moment from the API (e.g. when a token runs out), in UTC, for comparing with
/// `DateTime.now()`, not for showing. `null` unless it is an ISO datetime with `Z` or an offset: a
/// moment without a zone cannot be placed.
DateTime? parseInstantUtc(Object? value) {
  if (value is! String) return null;
  final parsed = DateTime.tryParse(value.trim());
  return parsed != null && parsed.isUtc ? parsed : null;
}

/// A Dushanbe wall-clock moment as the instant the API takes (`2026-11-10T13:00:00.000Z`): the
/// reverse of what [parseDate] does to an answer with a zone.
String formatApiInstant(DateTime dushanbeWallClock) {
  final w = dushanbeWallClock;
  final utc = DateTime.utc(w.year, w.month, w.day, w.hour, w.minute, w.second);
  return utc.subtract(dushanbeOffset).toIso8601String();
}

String _formatYmd(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// `YYYY-MM-DD` of a calendar day: the form the API takes for a date (no time, no zone).
String formatApiDate(DateTime date) => _formatYmd(date);

/// Today's `YYYY-MM-DD` in Dushanbe (UTC+5). The backend decides what is "past"
/// by Dushanbe's calendar, not the phone's local clock.
String dushanbeToday() {
  final nowDushanbe = DateTime.now().toUtc().add(dushanbeOffset);
  return _formatYmd(nowDushanbe);
}

/// Yesterday's `YYYY-MM-DD` in Dushanbe (UTC+5).
String dushanbeYesterday() {
  final yesterday = DateTime.now()
      .toUtc()
      .add(dushanbeOffset)
      .subtract(const Duration(days: 1));
  return _formatYmd(yesterday);
}

/// Groups a timestamp into `Сегодня` / `Вчера` / `DD.MM.YYYY` by Dushanbe calendar day.
String formatDayGroup(AppLocalizations l10n, Object? value) {
  final date = parseDate(value);
  if (date == null) return l10n.notSpecified;
  final ymd = _formatYmd(date);
  if (ymd == dushanbeToday()) return l10n.dateToday;
  if (ymd == dushanbeYesterday()) return l10n.dateYesterday;
  return formatDate(date);
}

/// Full month name + year, e.g. `Ноябрь 2026` or `November 2026`.
String formatMonthYear(AppLocalizations l10n, int month, int year) =>
    '${formatMonthName(l10n, month)} $year';

/// Full month name (1–12), e.g. `Ноябрь` or `November`.
String formatMonthName(AppLocalizations l10n, int month) {
  return switch (month) {
    1 => l10n.monthJan,
    2 => l10n.monthFeb,
    3 => l10n.monthMar,
    4 => l10n.monthApr,
    5 => l10n.monthMay,
    6 => l10n.monthJun,
    7 => l10n.monthJul,
    8 => l10n.monthAug,
    9 => l10n.monthSep,
    10 => l10n.monthOct,
    11 => l10n.monthNov,
    12 => l10n.monthDec,
    _ => month.toString().padLeft(2, '0'),
  };
}

/// The first `MM.YYYY` written in a server text, e.g. `11.2026` in "11.2026 - Оплата за группу …"
/// or "Скидка, 12.2026"; `null` when there is none or it is not a month (1–12) of a year 2000–2100.
({int month, int year})? monthInText(String? text) {
  if (text == null) return null;
  final match = _monthInText.firstMatch(text);
  if (match == null) return null;
  final month = int.parse(match.group(1)!);
  final year = int.parse(match.group(2)!);
  // A sum such as "1.2500" is not a month.
  if (month < 1 || month > 12 || year < 2000 || year > 2100) return null;
  return (month: month, year: year);
}

final _monthInText = RegExp(r'(?<!\d)(\d{1,2})\.(\d{4})(?!\d)');

/// Day and short month, e.g. `25 нояб` or `25 Nov`, joined with a non-breaking space so the
/// month never wraps onto its own line.
String formatDayMonthShort(AppLocalizations l10n, DateTime date) =>
    '${date.day}\u00A0${formatMonthShort(l10n, date.month)}';

/// Weekday and short date of a lesson, e.g. `Ср, 25 нояб`; `null` without a date. The weekday is
/// the one the API sent and is left out when there is none.
String? formatLessonDay(
  AppLocalizations l10n,
  DateTime? date,
  Weekday? weekday,
) {
  if (date == null) return null;
  final day = formatDayMonthShort(l10n, date);
  final short = weekday?.shortLabel(l10n);
  return short == null ? day : '$short, $day';
}

/// Short month name with a capital letter, for a month tab, e.g. `Нояб` or `Nov`. May is the one
/// month whose short form in a date (`14 мая`) is not its name, so the tab takes the name (`Май`).
String formatMonthTab(AppLocalizations l10n, int month) {
  if (month == 5) return l10n.monthMay;
  final short = formatMonthShort(l10n, month);
  if (short.isEmpty) return short;
  return '${short.substring(0, 1).toUpperCase()}${short.substring(1)}';
}

/// Short month name (1–12), e.g. `нояб` or `Nov`.
String formatMonthShort(AppLocalizations l10n, int month) {
  return switch (month) {
    1 => l10n.monthShortJan,
    2 => l10n.monthShortFeb,
    3 => l10n.monthShortMar,
    4 => l10n.monthShortApr,
    5 => l10n.monthShortMay,
    6 => l10n.monthShortJun,
    7 => l10n.monthShortJul,
    8 => l10n.monthShortAug,
    9 => l10n.monthShortSep,
    10 => l10n.monthShortOct,
    11 => l10n.monthShortNov,
    _ => l10n.monthShortDec,
  };
}

/// Whether a calendar day is today in Dushanbe; `false` on empty/invalid input.
bool isDushanbeToday(Object? value) {
  final date = parseDate(value);
  if (date == null) return false;
  return _formatYmd(date) == dushanbeToday();
}

/// Whether a calendar day is before today in Dushanbe; `false` on empty/invalid input.
bool isBeforeDushanbeToday(Object? value) {
  final date = parseDate(value);
  if (date == null) return false;
  return _formatYmd(date).compareTo(dushanbeToday()) < 0;
}

/// Whether a calendar day is after today in Dushanbe; `false` on empty/invalid input.
bool isAfterDushanbeToday(Object? value) {
  final date = parseDate(value);
  if (date == null) return false;
  return _formatYmd(date).compareTo(dushanbeToday()) > 0;
}

/// Earliest year accepted as a real birthday. The backend sends `0001-01-01` for "not set",
/// which must not be shown as `01.01.1 (2025 лет)`.
const int _earliestBirthYear = 1900;

/// Parses a birthday and returns `null` for a "not set" placeholder (`0001-01-01`), a year before
/// [_earliestBirthYear] or a day after today in Dushanbe. Use it instead of [parseDate] for birthdays.
DateTime? parseBirthday(Object? value) {
  final date = parseDate(value);
  if (date == null || date.year < _earliestBirthYear) return null;
  if (isAfterDushanbeToday(date)) return null;
  return date;
}

/// Full years from a birthday to today in Dushanbe; `null` on empty/invalid/future input.
int? ageFromBirthday(Object? birthday) {
  final birthDate = parseDate(birthday);
  if (birthDate == null) return null;
  final now = dushanbeNow();
  var age = now.year - birthDate.year;
  if (now.month < birthDate.month ||
      (now.month == birthDate.month && now.day < birthDate.day)) {
    age--;
  }
  return age >= 0 ? age : null;
}

/// `DD.MM.YYYY`, or an em dash when the value is empty or not a date.
/// Formats in Dushanbe calendar day.
String formatDate(Object? value) {
  final date = parseDate(value);
  if (date == null) return '—';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}

/// `DD.MM.YYYY HH:mm` in Dushanbe time, or an em dash when the value is empty or not a date.
/// A value with a zone or an offset (`...+05:00`, `...Z`) is moved to Dushanbe; one without is
/// read as it stands.
String formatDateTime(Object? value) {
  final date = parseDate(value);
  if (date == null) return '—';
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${formatDate(date)} $hour:$minute';
}

/// A time of day from `HH:mm`, `HH:mm:ss` (what the API sends and takes for lesson times) or a
/// [TimeOfDay]; `null` on empty input or an impossible time (`25:00`).
/// A lesson time is a wall-clock time of the center, with no zone: it is never shifted.
TimeOfDay? parseTime(Object? value) {
  if (value is TimeOfDay) return value;
  if (value is! String) return null;
  final match = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?$')
      .firstMatch(value.trim());
  if (match == null) return null;
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  if (hour > 23 || minute > 59) return null;
  return TimeOfDay(hour: hour, minute: minute);
}

/// `HH:mm` (24 hours), or an em dash when the value is empty or not a time. It is also the form
/// the API takes, so it formats the time that goes into a request body.
String formatTime(Object? value) {
  final time = parseTime(value);
  if (time == null) return '—';
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
