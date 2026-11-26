import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';

/// Wednesday 25 Nov 2026, 14:26 in Dushanbe. .NET DayOfWeek of a Wednesday is 3.
final _now = DateTime(2026, 11, 25, 14, 26);

MentorDashboard dashboard() => MentorDashboard.fromJson({
  'stats': {
    'totalStudents': 38,
    'activeGroups': 4,
    'completedLessons': 112,
    'averageRating': null,
  },
  'groups': [
    {
      'groupId': 1,
      'groupName': 'Английский A2',
      'courseName': '',
      'studentCount': 10,
      'status': 0,
      'classroomName': 'Каб. 3',
    },
    {
      'groupId': 2,
      'groupName': 'Английский B1',
      'courseName': '',
      'studentCount': 14,
      'status': 0,
      'classroomName': 'Каб. 3',
    },
    {
      'groupId': 3,
      'groupName': 'IELTS Intensive',
      'courseName': '',
      'studentCount': 8,
      'status': 0,
      'classroomName': 'Каб. 5',
    },
    {
      'groupId': 4,
      'groupName': 'Английский B2',
      'courseName': '',
      'studentCount': 9,
      'status': 0,
    },
  ],
  'weeklySchedule': [
    {
      'dayOfWeek': 3,
      'startTime': '16:00:00',
      'endTime': '17:30:00',
      'groupId': 3,
      'groupName': 'IELTS Intensive',
    },
    {
      'dayOfWeek': 3,
      'startTime': '10:00:00',
      'endTime': '11:30:00',
      'groupId': 1,
      'groupName': 'Английский A2',
    },
    {
      'dayOfWeek': 3,
      'startTime': '14:00:00',
      'endTime': '15:30:00',
      'groupId': 2,
      'groupName': 'Английский B1',
    },
    {
      'dayOfWeek': 3,
      'startTime': '12:00:00',
      'endTime': '13:00:00',
      'groupId': 4,
      'groupName': 'Английский B2',
    },
    {
      'dayOfWeek': 4,
      'startTime': '10:00:00',
      'endTime': '11:30:00',
      'groupId': 1,
      'groupName': 'Английский A2',
    },
  ],
  'recentLessons': [
    {
      'lessonId': 1,
      'groupId': 1,
      'groupName': 'Английский A2',
      'lessonDate': '2026-11-25',
      'presentCount': 9,
      'absentCount': 1,
    },
    {
      'lessonId': 2,
      'groupId': 9,
      'groupName': 'Математика 9',
      'lessonDate': '2026-11-24',
      'presentCount': 0,
      'absentCount': 0,
    },
    {
      'lessonId': 3,
      'groupId': 8,
      'groupName': 'Старая группа',
      'lessonDate': '2026-11-10',
      'presentCount': 0,
      'absentCount': 0,
    },
  ],
});

void main() {
  test('only today, in time order, with the phase of each lesson', () {
    final today = MentorToday.from(dashboard(), _now);

    expect(today.lessons.map((l) => l.groupName), [
      'Английский A2',
      'Английский B2',
      'Английский B1',
      'IELTS Intensive',
    ]);
    expect(today.lessons.map((l) => l.phase), [
      TodayPhase.marked,
      TodayPhase.unmarked,
      TodayPhase.now,
      TodayPhase.upcoming,
    ]);
    final marked = today.lessons.first;
    expect((marked.presentCount, marked.markedCount), (9, 10));
  });

  test('the lesson going on is the focus, with minutes left', () {
    final focus = MentorToday.from(dashboard(), _now).focus!;
    expect(focus.groupName, 'Английский B1');
    expect(focus.minutesToEnd, 64);
    expect(focus.studentCount, 14);
    expect(focus.classroom, 'Каб. 3');
  });

  test('after the last lesson there is no focus', () {
    final today = MentorToday.from(dashboard(), DateTime(2026, 11, 25, 20));
    expect(today.focus, isNull);
  });

  test('attention: unmarked lessons of the last days, not older ones', () {
    final today = MentorToday.from(dashboard(), _now);
    expect(today.unmarkedCount, 1);
    expect(today.attention.map((l) => l.groupName), ['Математика 9']);
    expect(today.activeGroups, 4);
  });
}
