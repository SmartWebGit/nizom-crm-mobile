import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';

/// Wednesday 25 Nov 2026, 14:26 in Dushanbe.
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

DayLesson lesson(
  int lessonId,
  int groupId,
  String groupName,
  String start,
  String end, {
  bool held = false,
  int mentorId = 7,
  int? scheduledMentorId,
  String? scheduledMentorName,
  bool unplanned = false,
}) => DayLesson.fromJson({
  'lessonId': lessonId,
  'groupId': groupId,
  'groupName': groupName,
  'mentorId': mentorId,
  'scheduledMentorId': scheduledMentorId ?? mentorId,
  'scheduledMentorName': scheduledMentorName,
  'isUnplanned': unplanned,
  'classroomName': null,
  'lessonDate': '2026-11-25T00:00:00',
  'startTime': start,
  'endTime': end,
  'isHeld': held,
  'heldSource': held ? 0 : null,
});

/// Not in time order, as the backend sorts unfilled first.
List<DayLesson> dayLessons() => [
  lesson(30, 3, 'IELTS Intensive', '16:00:00', '17:30:00'),
  lesson(1, 1, 'Английский A2', '10:00:00', '11:30:00', held: true),
  lesson(20, 2, 'Английский B1', '14:00:00', '15:30:00'),
  lesson(40, 4, 'Английский B2', '12:00:00', '13:00:00'),
];

UnmarkedLessons unmarked() => UnmarkedLessons(
  lessons: [
    UnmarkedLesson.fromJson({
      'lessonId': 2,
      'groupId': 9,
      'groupName': 'Математика 9',
      'lessonDate': '2026-11-24',
    }),
    UnmarkedLesson.fromJson({
      'lessonId': 3,
      'groupId': 8,
      'groupName': 'Старая группа',
      'lessonDate': '2026-11-10',
    }),
  ],
  total: 5,
);

MentorToday build({List<DayLesson>? lessons, DateTime? now}) =>
    MentorToday.from(
      dashboard: dashboard(),
      dayLessons: lessons ?? dayLessons(),
      unmarked: unmarked(),
      now: now ?? _now,
    );

void main() {
  test('only today, in time order, with the phase of each lesson', () {
    final today = build();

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
    final focus = build().focus!;
    expect(focus.groupName, 'Английский B1');
    expect(focus.minutesToEnd, 64);
    expect(focus.studentCount, 14);
    expect(focus.classroom, 'Каб. 3');
  });

  test('after the last lesson there is no focus', () {
    expect(build(now: DateTime(2026, 11, 25, 20)).focus, isNull);
  });

  test(
    'a substitution names the scheduled teacher; a group not his has no count',
    () {
      final today = build(
        lessons: [
          lesson(
            50,
            77,
            'Физика 8',
            '15:00:00',
            '16:00:00',
            scheduledMentorId: 12,
            scheduledMentorName: 'Шариф Каримов',
          ),
          lesson(
            51,
            1,
            'Английский A2',
            '17:00:00',
            '18:00:00',
            unplanned: true,
          ),
        ],
      );
      final (substitution, extra) = (today.lessons[0], today.lessons[1]);
      expect(substitution.substituteFor, 'Шариф Каримов');
      expect(substitution.studentCount, isNull);
      expect(extra.substituteFor, isNull);
      expect(extra.isUnplanned, isTrue);
    },
  );

  test('held by hand without attendance is marked, without numbers', () {
    final today = build(
      lessons: [
        lesson(60, 2, 'Английский B1', '09:00:00', '10:00:00', held: true),
      ],
    );
    expect(today.lessons.single.phase, TodayPhase.marked);
    expect(today.lessons.single.markedCount, isNull);
  });

  test(
    'attention: unmarked lessons of earlier days, old ones for the admin',
    () {
      final today = build();
      expect(today.attention.map((l) => l.groupName), [
        'Математика 9',
        'Старая группа',
      ]);
      expect(today.attention.map((l) => l.adminOnly), [false, true]);
      expect(today.attentionTotal, 5);
      // One of today's ended lessons is not marked, plus all five of earlier days.
      expect(today.unmarkedCount, 6);
      expect(today.activeGroups, 4);
    },
  );
}
