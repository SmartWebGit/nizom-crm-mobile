import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_en.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

void main() {
  test('formatDayMonthShort: day and short month, no year', () {
    final date = DateTime(2026, 11, 25);
    expect(formatDayMonthShort(AppLocalizationsRu(), date), '25 нояб');
    expect(formatDayMonthShort(AppLocalizationsEn(), date), '25 Nov');
  });

  test('formatMonthShort covers every month', () {
    final l10n = AppLocalizationsRu();
    final names = [for (var m = 1; m <= 12; m++) formatMonthShort(l10n, m)];
    expect(names.toSet(), hasLength(12));
  });

  test('isDushanbeToday: today yes, another day and junk no', () {
    expect(isDushanbeToday(dushanbeToday()), isTrue);
    expect(isDushanbeToday('2000-01-01'), isFalse);
    expect(isDushanbeToday(null), isFalse);
  });
}
