import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';

String _plain(String s) => s.replaceAll(' ', ' ');

void main() {
  group('formatTjs', () {
    test('groups thousands and drops zero decimals', () {
      expect(_plain(formatTjs(1234)), '1 234 TJS');
      expect(_plain(formatTjs(1234567)), '1 234 567 TJS');
    });
    test('keeps meaningful decimals with a comma', () {
      expect(_plain(formatTjs(1234.5)), '1 234,5 TJS');
    });
    test('handles zero and negatives', () {
      expect(formatTjs(0), '0\u00A0TJS');
      expect(_plain(formatTjs(-1500)), '-1 500 TJS');
    });
    test('a signed sum says which way the money went', () {
      expect(_plain(formatSignedTjs(1500)), '+1 500 TJS');
      expect(_plain(formatSignedTjs(-1500)), '−1 500 TJS');
      expect(formatSignedTjs(0), '0\u00A0TJS');
    });
    test('a sum for a narrow place goes without the currency', () {
      expect(_plain(formatAmount(1234.5)), '1 234,5');
    });
    test('a share has at most one digit after the comma', () {
      expect(_plain(formatPercent(88)), '88 %');
      expect(_plain(formatPercent(88.84)), '88,8 %');
      expect(_plain(formatPercent(-14.8)), '-14,8 %');
    });
  });

  group('parseDate', () {
    test('parses ISO, date-only and day-first formats', () {
      expect(parseDate('2026-06-11'), DateTime(2026, 6, 11));
      expect(parseDate('11-06-2026'), DateTime(2026, 6, 11));
      expect(parseDate('11.06.2026'), DateTime(2026, 6, 11));
      expect(parseDate('2026-06-11T10:30:00')?.day, 11);
    });
    test('rejects empty and impossible dates', () {
      expect(parseDate(null), isNull);
      expect(parseDate(''), isNull);
      expect(parseDate('31-02-2026'), isNull);
    });
    test('formatDate prints DD.MM.YYYY or a dash', () {
      expect(formatDate('2026-06-01'), '01.06.2026');
      expect(formatDate(null), '—');
    });
  });

  group('formatDateTime', () {
    test('moves a UTC time to Dushanbe', () {
      expect(formatDateTime('2026-10-27T10:25:00Z'), '27.10.2026 15:25');
    });
    test('moves an offset time to Dushanbe', () {
      expect(formatDateTime('2026-10-27T10:25:00+03:00'), '27.10.2026 12:25');
    });
    test('reads a time without a zone as it stands', () {
      expect(formatDateTime('2026-10-27T08:05:00'), '27.10.2026 08:05');
    });
    test('crosses midnight with the date', () {
      expect(formatDateTime('2026-10-27T20:30:00Z'), '28.10.2026 01:30');
    });
    test('prints a dash for an empty or broken value', () {
      expect(formatDateTime(null), '—');
      expect(formatDateTime(''), '—');
      expect(formatDateTime('not a date'), '—');
    });
  });

  group('formatScore', () {
    test('a whole number has no fraction', () {
      expect(formatScore(8), '8');
      expect(formatScore(8.0), '8');
      expect(formatScore(0), '0');
      expect(formatScore(100), '100');
    });
    test('a fraction keeps one digit', () {
      expect(formatScore(7.5), '7.5');
      expect(formatScore(0.5), '0.5');
    });
  });

  test('formatScoreField: blank for no grade and 0, else the score', () {
    expect(formatScoreField(null), '');
    expect(formatScoreField(0), '');
    expect(formatScoreField(8), '8');
    expect(formatScoreField(7.5), '7.5');
  });

  test(
    'formatShortNamesDistinct: short names, full ones where two collide',
    () {
      expect(
        formatShortNamesDistinct([
          'Каримова Мадина',
          'Шарипов Рустам',
          'Каримова  Малика',
          'Али',
          null,
        ]),
        ['Каримова Мадина', 'Шарипов Р.', 'Каримова Малика', 'Али', ''],
      );
      expect(formatShortNamesDistinct(['Шарипов Рустам']), ['Шарипов Р.']);
      expect(formatShortNamesDistinct(const []), isEmpty);
      // Namesakes stay namesakes; no name stays blank.
      expect(
        formatShortNamesDistinct(['Али Валиев', 'Али Валиев', null, null]),
        ['Али Валиев', 'Али Валиев', '', ''],
      );
    },
  );
}
