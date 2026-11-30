import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';

Map<String, dynamic> _json({
  Object? status = 0,
  Object? course = const {'id': 1, 'courseName': 'Flutter'},
}) => {
  'id': 5,
  'name': 'FL-01',
  'description': '  ',
  'status': status,
  'startDate': '2026-09-01',
  'endDate': '01-12-2026',
  'mentor': {'id': 2, 'fullName': 'Али Валиев'},
  'course': course,
  'isCluster': false,
  'currentWeek': 6,
  'totalWeeks': 24,
  'currentStudentsCount': 9,
  'classroom': {'id': 1, 'name': 'A-1', 'capacity': 12},
  'lessonDays': '1, 3,5',
  'lessonStartTime': '18:00:00',
  'lessonEndTime': '19:30:00',
};

void main() {
  test('Group.fromJson maps the backend payload', () {
    final group = Group.fromJson(_json());
    expect(group.name, 'FL-01');
    expect(group.description, isNull);
    expect(group.status, GroupStatus.active);
    expect(group.courseName, 'Flutter');
    expect(group.mentor.fullName, 'Али Валиев');
    expect(group.lessonDays, {
      Weekday.monday,
      Weekday.wednesday,
      Weekday.friday,
    });
    expect(group.timeRange, '18:00 — 19:30');
    expect(group.endDate, DateTime(2026, 12));
    expect(group.progressPercent, 25);
    expect(group.classroom?.capacity, 12);
  });

  test('unknown status and missing course do not crash', () {
    final group = Group.fromJson(_json(status: 99, course: null));
    expect(group.status, isNull);
    expect(group.courseName, isNull);
  });

  test('progress is 0 when the course length is unknown', () {
    final json = _json()..['totalWeeks'] = 0;
    expect(Group.fromJson(json).progress, 0);
  });

  test('Weekday.parseList skips garbage', () {
    expect(Weekday.parseList('7,x,9'), {Weekday.sunday});
    expect(Weekday.parseList(null), isEmpty);
  });

  test('missing or broken nested objects fall back instead of crashing', () {
    final json = _json()
      ..['mentor'] = null
      ..['classroom'] = 'A-1'
      ..['imagePath'] = '  ';
    final group = Group.fromJson(json);
    expect(group.mentor, GroupMentor.none);
    expect(group.classroom, isNull);
    expect(group.imageUrl, isNull);
  });

  test(
    'two parses of the same answer are equal; copyWith changes one field',
    () {
      final a = Group.fromJson(_json());
      final b = Group.fromJson(_json());
      expect(a, b);
      expect(a.hashCode, b.hashCode);

      final renamed = a.copyWith(name: 'FL-02');
      expect(renamed.name, 'FL-02');
      expect(renamed.id, a.id);
      expect(renamed, isNot(a));
    },
  );
}
