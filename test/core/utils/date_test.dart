import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

void main() {
  group('toDushanbe & timezone handling', () {
    test('converts UTC time to UTC+5 Dushanbe time', () {
      final utc = DateTime.utc(2026, 6, 11, 20);
      final dushanbe = toDushanbe(utc);
      expect(dushanbe.year, 2026);
      expect(dushanbe.month, 6);
      expect(dushanbe.day, 12);
      expect(dushanbe.hour, 1);
      expect(dushanbe.minute, 0);
    });

    test('midnight boundary in Dushanbe: 18:59:59Z and 19:00:00Z', () {
      final beforeMidnight = parseDate('2026-06-11T18:59:59Z');
      expect(beforeMidnight?.day, 11);
      expect(formatDate('2026-06-11T18:59:59Z'), '11.06.2026');

      final atMidnight = parseDate('2026-06-11T19:00:00Z');
      expect(atMidnight?.day, 12);
      expect(formatDate('2026-06-11T19:00:00Z'), '12.06.2026');
    });

    test('2026-06-11T20:00:00Z -> 12.06.2026 (по Душанбе)', () {
      expect(formatDate('2026-06-11T20:00:00Z'), '12.06.2026');
    });

    test('ISO strings with and without timezone offset', () {
      // ISO-строка без смещения НЕ сдвигается по поясу (календарное время)
      expect(formatDate('2026-11-07T00:00:00'), '07.11.2026');

      // ISO-строки со смещением ('Z', '+00:00', '+05:00') переводятся в Душанбе
      expect(formatDate('2026-09-03T10:15:00Z'), '03.09.2026');
      expect(formatDate('2026-10-25T18:45:46+05:00'), '25.10.2026');
      expect(formatDate('2026-06-11T20:00:00+00:00'), '12.06.2026');
    });

    test('2026-06-11 остаётся 11.06.2026 (date-only not shifted)', () {
      final parsed = parseDate('2026-06-11');
      expect(parsed?.year, 2026);
      expect(parsed?.month, 6);
      expect(parsed?.day, 11);
      expect(formatDate('2026-06-11'), '11.06.2026');
    });

    test('11-06-2026 (DD-MM-YYYY) -> 11 июня, не 6 ноября', () {
      final parsed = parseDate('11-06-2026');
      expect(parsed?.day, 11);
      expect(parsed?.month, 6);
      expect(parsed?.year, 2026);
      expect(formatDate('11-06-2026'), '11.06.2026');
    });
  });

  group('dushanbeToday, isBeforeDushanbeToday, isAfterDushanbeToday', () {
    test('dushanbeToday returns YYYY-MM-DD', () {
      final today = dushanbeToday();
      expect(RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(today), isTrue);
    });

    test('isBeforeDushanbeToday and isAfterDushanbeToday check against Dushanbe today', () {
      final today = dushanbeToday();
      expect(isBeforeDushanbeToday('1990-01-01'), isTrue);
      expect(isAfterDushanbeToday('1990-01-01'), isFalse);

      expect(isAfterDushanbeToday('2099-01-01'), isTrue);
      expect(isBeforeDushanbeToday('2099-01-01'), isFalse);

      expect(isBeforeDushanbeToday(today), isFalse);
      expect(isAfterDushanbeToday(today), isFalse);

      expect(isBeforeDushanbeToday(null), isFalse);
      expect(isAfterDushanbeToday(null), isFalse);
    });
  });

  group('ageFromBirthday', () {
    test('calculates full years to today', () {
      // Born on 1 January: the birthday of this year has always come already.
      final year = parseDate(dushanbeToday())!.year;
      expect(ageFromBirthday('1990-01-01'), year - 1990);
      expect(ageFromBirthday('2099-01-01'), isNull);
      expect(ageFromBirthday(null), isNull);
      expect(ageFromBirthday(''), isNull);
    });
  });

  group('parseBirthday', () {
    test('keeps a real birthday', () {
      final date = parseBirthday('1994-05-10');
      expect(date?.year, 1994);
      expect(date?.month, 5);
      expect(date?.day, 10);
    });

    test('treats the backend "not set" placeholder as missing', () {
      expect(parseBirthday('0001-01-01'), isNull);
      expect(parseBirthday('0001-01-01T00:00:00'), isNull);
      expect(parseBirthday('1899-12-31'), isNull);
    });

    test('rejects a future date, empty and invalid input', () {
      expect(parseBirthday('2099-01-01'), isNull);
      expect(parseBirthday(null), isNull);
      expect(parseBirthday(''), isNull);
      expect(parseBirthday('not a date'), isNull);
    });
  });

  group('monthInText', () {
    test('reads the first MM.YYYY of a server note', () {
      expect(monthInText('11.2026 - Оплата за группу Flutter'), (
        month: 11,
        year: 2026,
      ));
      expect(monthInText('Скидка, 12.2026'), (month: 12, year: 2026));
      expect(monthInText('3.2027'), (month: 3, year: 2027));
    });

    test('no month, a wrong month or a longer number is null', () {
      expect(monthInText(null), isNull);
      expect(monthInText(''), isNull);
      expect(monthInText('cash: 500'), isNull);
      expect(monthInText('13.2026 - ...'), isNull);
      expect(monthInText('00.2026'), isNull);
      expect(monthInText('11.20265'), isNull);
      expect(monthInText('Скидка 1.2500'), isNull);
    });
  });
}
