import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';

void main() {
  group('AttendanceStatus', () {
    test('maps the backend values and ignores unknown ones', () {
      expect(AttendanceStatus.fromValue(0), AttendanceStatus.present);
      expect(AttendanceStatus.fromValue(1), AttendanceStatus.absent);
      expect(AttendanceStatus.fromValue(2), AttendanceStatus.late);
      expect(AttendanceStatus.fromValue(3), AttendanceStatus.excused);
      expect(AttendanceStatus.fromValue(null), isNull);
      expect(AttendanceStatus.fromValue(9), isNull);
    });

    test('tap cycle starts at Present and never returns to "not marked"', () {
      var status = AttendanceStatus.next(null);
      expect(status, AttendanceStatus.present);

      final visited = <AttendanceStatus>[];
      for (var i = 0; i < 8; i++) {
        status = AttendanceStatus.next(status);
        visited.add(status);
      }
      expect(visited.first, AttendanceStatus.late);
      expect(visited.toSet(), AttendanceStatus.values.toSet());
    });
  });
}
