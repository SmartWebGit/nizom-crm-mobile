import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/gender_label.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_en.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_tg.dart';

String _plain(String s) => s.replaceAll('\u00A0', ' ');

void main() {
  final ru = AppLocalizationsRu();
  final en = AppLocalizationsEn();
  final tg = AppLocalizationsTg();

  group('formatMonthYear & formatDayGroup', () {
    test('formats full localized month name and year', () {
      expect(formatMonthYear(ru, 11, 2026), 'Ноябрь 2026');
      expect(formatMonthYear(en, 11, 2026), 'November 2026');
      expect(formatMonthYear(tg, 11, 2026), 'Ноябр 2026');
      expect(formatMonthYear(ru, 1, 2026), 'Январь 2026');
    });

    test('groups today, yesterday and older dates by Dushanbe calendar', () {
      expect(formatDayGroup(ru, dushanbeToday()), ru.dateToday);
      expect(formatDayGroup(ru, dushanbeYesterday()), ru.dateYesterday);
      expect(formatDayGroup(ru, '2026-10-14'), '14.10.2026');
      expect(formatDayGroup(ru, null), ru.notSpecified);
    });
  });

  group('formatPhone & formatShortName & sanitizeBackendText', () {
    test('formats Tajik phone numbers and preserves masked numbers', () {
      expect(formatPhone('931234567'), '+992 93 123 45 67');
      expect(formatPhone('+992931234567'), '+992 93 123 45 67');
      expect(formatPhone('992 93 123-45-67'), '+992 93 123 45 67');
      expect(formatPhone('+99********04'), '+99********04');
      expect(formatPhone(''), '');
      expect(formatPhone(null), '');
    });

    test('shortens full name to surname and initial', () {
      expect(formatShortName('Шарипов Рустам'), 'Шарипов Р.');
      expect(formatShortName('Раҳимов   Далер Саидович'), 'Раҳимов Д.');
      expect(formatShortName('Алишер'), 'Алишер');
      expect(formatShortName(''), '');
    });

    test(
      'replaces raw somoni and internal IDs while keeping group numbers',
      () {
        expect(
          _plain(sanitizeBackendText('Выплата 500 сомони (ID: 42)')),
          'Выплата 500 TJS',
        );
        expect(
          _plain(sanitizeBackendText('Пардохт 1200,5 сомонӣ ID 19')),
          'Пардохт 1 200,5 TJS',
        );
        expect(sanitizeBackendText('ID=276'), '');
        expect(
          sanitizeBackendText('Оплата (ID=276) · 300 сомони'),
          'Оплата · 300 TJS',
        );
        expect(
          sanitizeBackendText('Урок · ID=276'),
          'Урок',
        );
        expect(
          sanitizeBackendText('Урок в группе Flutter #1'),
          'Урок в группе Flutter #1',
        );
      },
    );
  });

  group('Weekday & Gender & ICU plurals', () {
    test('Weekday.fromNumber handles 0 as Sunday and returns full labels', () {
      expect(Weekday.fromNumber(1)?.fullLabel(ru), 'Понедельник');
      expect(Weekday.fromNumber(1)?.fullLabel(en), 'Monday');
      expect(Weekday.fromNumber(1)?.fullLabel(tg), 'Душанбе');
      expect(Weekday.fromNumber(0), Weekday.sunday);
      expect(Weekday.fromNumber(7)?.fullLabel(ru), 'Воскресенье');
      expect(Weekday.fromNumber(99), isNull);
    });

    test('Gender parses 0/1 safely and returns localized labels', () {
      expect(Gender.fromValue(0), Gender.male);
      expect(Gender.fromValue(1), Gender.female);
      expect(Gender.fromValue('1'), Gender.female);
      expect(Gender.fromValue(2), isNull);
      expect(Gender.fromValue(null), isNull);
      expect(Gender.male.label(ru), 'Мужской');
      expect(Gender.female.label(ru), 'Женский');
      expect(Gender.male.label(tg), 'Мард');
      expect(Gender.female.label(tg), 'Зан');
    });

    test('studentsCount and profileAgeYears decline correctly', () {
      expect(ru.studentsCount(1), '1 студент');
      expect(ru.studentsCount(2), '2 студента');
      expect(ru.studentsCount(5), '5 студентов');
      expect(ru.studentsCount(21), '21 студент');
      expect(en.studentsCount(1), '1 student');
      expect(en.studentsCount(5), '5 students');
      expect(tg.studentsCount(5), '5 донишҷӯ');

      expect(ru.profileAgeYears(1), '1 год');
      expect(ru.profileAgeYears(3), '3 года');
      expect(ru.profileAgeYears(20), '20 лет');
      expect(ru.profileAgeYears(21), '21 год');
    });
  });
}
