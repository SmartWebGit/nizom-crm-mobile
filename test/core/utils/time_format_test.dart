import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/utils/date.dart';

void main() {
  group('parseTime', () {
    test('reads HH:mm and HH:mm:ss', () {
      expect(parseTime('14:00'), const TimeOfDay(hour: 14, minute: 0));
      expect(parseTime('14:00:00'), const TimeOfDay(hour: 14, minute: 0));
      expect(parseTime('9:05'), const TimeOfDay(hour: 9, minute: 5));
    });

    test('is null for empty input, a bad string or an impossible time', () {
      expect(parseTime(null), isNull);
      expect(parseTime(''), isNull);
      expect(parseTime('abc'), isNull);
      expect(parseTime('25:00'), isNull);
      expect(parseTime('10:60'), isNull);
    });

    test('passes a TimeOfDay through', () {
      const time = TimeOfDay(hour: 8, minute: 30);
      expect(parseTime(time), time);
    });
  });

  group('formatTime', () {
    test('prints HH:mm with leading zeros', () {
      expect(formatTime('09:05:00'), '09:05');
      expect(formatTime(const TimeOfDay(hour: 7, minute: 3)), '07:03');
    });

    test('prints a dash when there is no time', () {
      expect(formatTime(null), '—');
      expect(formatTime('25:00'), '—');
    });
  });
}
