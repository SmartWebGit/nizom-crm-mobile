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
      expect(formatTjs(0), '0 TJS');
      expect(_plain(formatTjs(-1500)), '-1 500 TJS');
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
}
