import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_en.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

void main() {
  test('formatDayMonthShort: day and short month, no year', () {
    final date = DateTime(2026, 11, 25);
    expect(formatDayMonthShort(AppLocalizationsRu(), date), '25\u00A0нояб');
    expect(formatDayMonthShort(AppLocalizationsEn(), date), '25\u00A0Nov');
  });

  test('formatMonthShort covers every month', () {
    final l10n = AppLocalizationsRu();
    final names = [for (var m = 1; m <= 12; m++) formatMonthShort(l10n, m)];
    expect(names.toSet(), hasLength(12));
  });

  test('formatMonthTab: a capitalized short month for a tab', () {
    final ru = AppLocalizationsRu();
    expect(formatMonthTab(ru, 11), 'Нояб');
    expect(formatMonthTab(ru, 9), 'Сент');
    expect(formatMonthTab(AppLocalizationsEn(), 11), 'Nov');
    // In a date it is "14 мая"; a tab is the month's name.
    expect(formatMonthTab(ru, 5), 'Май');
    expect(formatMonthShort(ru, 5), 'мая');
  });

  test('isDushanbeToday: today yes, another day and junk no', () {
    expect(isDushanbeToday(dushanbeToday()), isTrue);
    expect(isDushanbeToday('2000-01-01'), isFalse);
    expect(isDushanbeToday(null), isFalse);
  });

  test('formatLessonDay: weekday from the API, then day and month', () {
    final l10n = AppLocalizationsRu();
    final date = DateTime(2026, 11, 25);
    final weekday = Weekday.wednesday.shortLabel(l10n);
    expect(
      formatLessonDay(l10n, date, Weekday.wednesday),
      '$weekday, 25\u00A0нояб',
    );
    expect(formatLessonDay(l10n, date, null), '25\u00A0нояб');
    expect(formatLessonDay(l10n, null, Weekday.wednesday), isNull);
  });

  test('dushanbeNow: the same calendar day as dushanbeToday', () {
    expect(formatApiDate(dushanbeNow()), dushanbeToday());
  });
}
