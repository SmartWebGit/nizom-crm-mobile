import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Day of the week as the backend numbers it in `lessonDays`: 1 = Monday ... 7 = Sunday.
enum Weekday {
  monday(1),
  tuesday(2),
  wednesday(3),
  thursday(4),
  friday(5),
  saturday(6),
  sunday(7);

  const Weekday(this.number);

  final int number;

  /// `"1,3,5"` -> {monday, wednesday, friday}. Unknown or broken parts are skipped.
  static Set<Weekday> parseList(String? csv) {
    if (csv == null || csv.isEmpty) return const {};
    final result = <Weekday>{};
    for (final part in csv.split(',')) {
      final number = int.tryParse(part.trim());
      for (final day in values) {
        if (day.number == number) result.add(day);
      }
    }
    return result;
  }

  /// `null` if unknown. Treats Sunday `0` (used in some schedule payloads) as [Weekday.sunday].
  static Weekday? fromNumber(int? number) {
    if (number == null) return null;
    final normalized = number == 0 ? 7 : number;
    for (final day in values) {
      if (day.number == normalized) return day;
    }
    return null;
  }

  String shortLabel(AppLocalizations l10n) => switch (this) {
    Weekday.monday => l10n.dayMon,
    Weekday.tuesday => l10n.dayTue,
    Weekday.wednesday => l10n.dayWed,
    Weekday.thursday => l10n.dayThu,
    Weekday.friday => l10n.dayFri,
    Weekday.saturday => l10n.daySat,
    Weekday.sunday => l10n.daySun,
  };

  String fullLabel(AppLocalizations l10n) => switch (this) {
    Weekday.monday => l10n.dayMonday,
    Weekday.tuesday => l10n.dayTuesday,
    Weekday.wednesday => l10n.dayWednesday,
    Weekday.thursday => l10n.dayThursday,
    Weekday.friday => l10n.dayFriday,
    Weekday.saturday => l10n.daySaturday,
    Weekday.sunday => l10n.daySunday,
  };
}
