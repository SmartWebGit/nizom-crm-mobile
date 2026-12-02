import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_sort_provider.dart';

Group _group(int id, String name, {String days = '', String start = ''}) =>
    Group.fromJson({
      'id': id,
      'name': name,
      'status': 0,
      'lessonDays': days,
      'lessonStartTime': start,
      'lessonEndTime': start.isEmpty ? '' : '23:00:00',
    });

// Monday 23 November 2026, 10:00 in Dushanbe.
final _mondayMorning = DateTime(2026, 11, 23, 10);

final _wednesday = _group(1, 'Wednesday', days: '3', start: '09:00:00');
final _mondayLate = _group(2, 'monday late', days: '1', start: '16:00:00');
final _mondayNoon = _group(3, 'Monday noon', days: '1', start: '12:00:00');
final _noSchedule = _group(4, 'Без расписания');
final _sameTimeB = _group(5, 'b same time', days: '1', start: '12:00:00');

List<String> _names(List<Group> groups) => [for (final g in groups) g.name];

void main() {
  List<Group> sort(
    List<Group> groups,
    GroupsSort by, {
    Map<int, int> attendance = const {},
  }) => sortGroups(groups, by, clock: _mondayMorning, attendance: attendance);

  group('nextLesson', () {
    test('the soonest lesson first, a group without a schedule last', () {
      expect(
        _names(
          sort([
            _noSchedule,
            _wednesday,
            _mondayLate,
            _mondayNoon,
          ], GroupsSort.nextLesson),
        ),
        ['Monday noon', 'monday late', 'Wednesday', 'Без расписания'],
      );
    });

    test('a lesson going on now comes before any later one', () {
      final now = _group(6, 'Now', days: '1', start: '09:30:00');
      expect(
        _names(sort([_mondayNoon, now], GroupsSort.nextLesson)).first,
        'Now',
      );
    });

    test('the same start time is ordered by name', () {
      expect(_names(sort([_sameTimeB, _mondayNoon], GroupsSort.nextLesson)), [
        'b same time',
        'Monday noon',
      ]);
    });
  });

  test('name ignores letter case', () {
    expect(
      _names(sort([_wednesday, _mondayNoon, _mondayLate], GroupsSort.name)),
      ['monday late', 'Monday noon', 'Wednesday'],
    );
  });

  group('lowAttendance', () {
    test('the lowest attendance first, a group without it last', () {
      expect(
        _names(
          sort(
            [_wednesday, _mondayLate, _mondayNoon],
            GroupsSort.lowAttendance,
            attendance: {1: 90, 3: 60},
          ),
        ),
        ['Monday noon', 'Wednesday', 'monday late'],
      );
    });

    test('a group at 100 % still comes before one with no data', () {
      expect(
        _names(
          sort(
            [_mondayLate, _wednesday],
            GroupsSort.lowAttendance,
            attendance: {1: 100},
          ),
        ),
        ['Wednesday', 'monday late'],
      );
    });
  });

  test('leaves the list it was given as it was', () {
    final groups = [_wednesday, _mondayNoon];
    sort(groups, GroupsSort.name);
    expect(_names(groups), ['Wednesday', 'Monday noon']);
  });
}
