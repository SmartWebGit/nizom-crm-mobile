import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_card_stats.dart';

/// Monday and Wednesday, 14:00–15:30. `status`: 0 active, 2 completed.
Group _group({int status = 0}) => Group.fromJson({
  'id': 1,
  'name': 'A1',
  'status': status,
  'lessonDays': '1,3',
  'lessonStartTime': '14:00:00',
  'lessonEndTime': '15:30:00',
});

final _mondayDuring = DateTime(2026, 11, 23, 14, 30);
final _mondayAfter = DateTime(2026, 11, 23, 16);
const _behind = GroupCardStats(attendancePercent: 70, journalMissing: true);

void main() {
  test('a lesson going on now is live', () {
    final status = GroupCardStatus.of(_group(), now: _mondayDuring);
    expect(status.live, isTrue);
    expect(status.done, isFalse);
  });

  test('after the lesson it is not live', () {
    expect(GroupCardStatus.of(_group(), now: _mondayAfter).live, isFalse);
  });

  test(
    'the next day is today until the lesson ends, else the next lesson day',
    () {
      expect(
        GroupCardStatus.of(_group(), now: _mondayDuring).nextDay,
        Weekday.monday,
      );
      expect(
        GroupCardStatus.of(_group(), now: _mondayAfter).nextDay,
        Weekday.wednesday,
      );
      final tuesday = DateTime(2026, 11, 24, 10);
      expect(
        GroupCardStatus.of(_group(), now: tuesday).nextDay,
        Weekday.wednesday,
      );
    },
  );

  test('an inactive group or one before its startDate is never live', () {
    expect(
      GroupCardStatus.of(_group(status: 1), now: _mondayDuring).live,
      isFalse,
    );
    final future = Group.fromJson({
      'id': 2,
      'name': 'Future',
      'status': 0,
      'startDate': '2026-12-01',
      'lessonDays': '1,3',
      'lessonStartTime': '14:00:00',
      'lessonEndTime': '15:30:00',
    });
    expect(GroupCardStatus.of(future, now: _mondayDuring).live, isFalse);
  });

  test('a finished course is never live and never behind with the journal', () {
    final status = GroupCardStatus.of(
      _group(status: 2),
      now: _mondayDuring,
      stats: _behind,
    );
    expect(status.done, isTrue);
    expect(status.live, isFalse);
    expect(status.journalMissing, isFalse);
    // the attendance is still shown
    expect(status.attendancePercent, 70);
  });

  test('an active group takes "journal not filled" from the stats', () {
    final status = GroupCardStatus.of(
      _group(),
      now: _mondayAfter,
      stats: _behind,
    );
    expect(status.journalMissing, isTrue);
  });

  test('without stats: nothing missing, no attendance, no warning', () {
    final status = GroupCardStatus.of(_group(), now: _mondayAfter);
    expect(status.journalMissing, isFalse);
    expect(status.attendancePercent, isNull);
    expect(status.lowAttendance, isFalse);
  });

  test('attendance under 85 % is low, 85 % is not', () {
    GroupCardStatus withPercent(int percent) => GroupCardStatus.of(
      _group(),
      now: _mondayAfter,
      stats: GroupCardStats(attendancePercent: percent),
    );
    expect(withPercent(84).lowAttendance, isTrue);
    expect(
      withPercent(GroupCardStatus.lowAttendanceBelow).lowAttendance,
      isFalse,
    );
  });
}
