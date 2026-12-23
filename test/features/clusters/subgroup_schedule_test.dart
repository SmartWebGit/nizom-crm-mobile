import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohorts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_pick.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_result.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_plan.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule_draft.dart';

import '../../support/fake_http_adapter.dart';

/// The calendar day [offset] days from today in Dushanbe.
DateTime _day(int offset) {
  final today = parseDate(dushanbeToday())!;
  return DateTime(today.year, today.month, today.day + offset);
}

/// A lesson day as the server sends it: midnight UTC.
String _iso(DateTime day) => '${formatApiDate(day)}T00:00:00Z';

SubgroupSchedule _byDates({
  required List<DateTime> dates,
  Map<DateTime, int> mentors = const {},
  DateTime? blockEnd,
  int left = 2,
}) => SubgroupSchedule.fromJson({
  'useExplicitLessonDates': true,
  'lessonStartTime': '14:00:00',
  'lessonEndTime': '15:30:00',
  'mentors': [
    {'id': 7, 'fullName': 'Каримов Али'},
    {'id': 12, 'fullName': 'Рахим Мурод'},
  ],
  'lessonDates': [for (final day in dates) _iso(day)],
  'lessonMentors': [
    for (final entry in mentors.entries)
      {'date': _iso(entry.key), 'mentorId': entry.value, 'mentorName': 'x'},
  ],
  'startDate': _iso(_day(-20)),
  'endDate': _iso(dates.isEmpty ? _day(-1) : dates.last),
  if (blockEnd != null)
    'currentLessonBlock': {
      'name': 'Блок 1',
      'to': _iso(blockEnd),
      'lessonsLeft': left,
    },
});

void main() {
  group('LessonDatesPick', () {
    final monday = DateTime(2027, 2);
    final tuesday = DateTime(2027, 2, 2);

    test('a tap adds a day, gives it to the mentor in hand, then drops it', () {
      var pick = const LessonDatesPick().toggle(monday, null);
      expect(pick.dates, {monday});
      expect(pick.countOf(null), 1);

      pick = pick.toggle(monday, 7);
      expect(pick.mentorByDate, {monday: 7});
      expect(pick.countOf(null), 0);

      pick = pick.toggle(monday, 12);
      expect(pick.mentorByDate, {monday: 12});

      pick = pick.toggle(monday, 12);
      expect(pick.dates, isEmpty);
      expect(pick.mentorByDate, isEmpty);
    });

    test('with nobody in hand a tap drops a day whoever teaches then', () {
      final pick = LessonDatesPick(
        dates: {monday, tuesday},
        mentorByDate: {monday: 7},
      ).toggle(monday, null);
      expect(pick.sorted, [tuesday]);
      expect(pick.mentorByDate, isEmpty);
    });
  });

  group('SubgroupSchedule', () {
    test('lesson days are calendar days, however the server words them', () {
      final schedule = _byDates(
        dates: [_day(1), _day(3)],
        mentors: {_day(1): 12},
      );
      expect(schedule.lessonDates, [_day(1), _day(3)]);
      expect(schedule.mentorByDate, {_day(1): 12});
      expect(schedule.mentors.map((mentor) => mentor.id), [7, 12]);
    });

    test('the block is over only for a subgroup that was started', () {
      bool over(int status) =>
          SubgroupSchedule.fromJson({'scheduleExpired': true, 'status': status})
              .blockOver;
      expect(over(0), isTrue);
      expect(over(1), isFalse, reason: 'never started');
    });
  });

  group('SubgroupScheduleDraft', () {
    test('a weekday term that is over is offered to the end of the group', () {
      final draft = SubgroupScheduleDraft.of(
        SubgroupSchedule(
          lessonDays: const {Weekday.monday},
          lessonStartTime: '09:00:00',
          lessonEndTime: '10:30:00',
          startDate: _day(-60),
          endDate: _day(-3),
        ),
        cohortStart: _day(-60),
        cohortEnd: _day(90),
      );
      expect(draft.byDates, isFalse);
      expect(draft.from, _day(-60));
      expect(draft.to, _day(90));
      expect(draft.changesPast, isFalse, reason: 'the start is as it was');
      expect(draft.isComplete, isTrue);
    });

    test('moving an end of the term into the past needs a reason', () {
      final draft = SubgroupScheduleDraft.of(
        SubgroupSchedule(startDate: _day(-60), endDate: _day(30)),
      );
      expect(draft.copyWith(from: _day(-10)).changesPast, isTrue);
      expect(draft.copyWith(to: _day(-1)).changesPast, isTrue);
      expect(draft.copyWith(to: _day(60)).changesPast, isFalse);
      expect(
        draft.copyWith(to: _day(-1), byDates: true).changesPast,
        isFalse,
        reason: 'the term is not sent with dates',
      );
    });

    test('a mentor who left the team does not come back with their day', () {
      final draft = SubgroupScheduleDraft.of(
        _byDates(dates: [_day(1), _day(2)], mentors: {_day(1): 7, _day(2): 99}),
      );
      expect(draft.lessons.dates, {_day(1), _day(2)});
      expect(draft.lessons.mentorByDate, {_day(1): 7});
    });

    test('a new block is asked about while the current one has lessons', () {
      final draft = SubgroupScheduleDraft.of(
        _byDates(dates: [_day(1), _day(3)], blockEnd: _day(3)),
      );
      LessonDatesPick plus(Set<DateTime> days) =>
          LessonDatesPick(dates: {...draft.lessons.dates, ...days});

      expect(draft.asksNewBlock, isFalse, reason: 'nothing was added');
      expect(
        draft.copyWith(lessons: plus({_day(2)})).asksNewBlock,
        isFalse,
        reason: 'inside the block',
      );
      final later = draft.copyWith(lessons: plus({_day(8)}));
      expect(later.asksNewBlock, isTrue);
      expect(later.datesPlan.startNewBlock, isFalse);
      expect(later.copyWith(startNewBlock: true).datesPlan.toJson(), {
        'dates': [
          formatApiDate(_day(1)),
          formatApiDate(_day(3)),
          formatApiDate(_day(8)),
        ],
        'lessonStartTime': '14:00',
        'lessonEndTime': '15:30',
        'startNewBlock': true,
      });
      expect(
        draft.copyWith(lessons: LessonDatesPick(dates: {_day(8)})).asksNewBlock,
        isFalse,
        reason: 'the block loses its last lessons: the server opens the next',
      );
    });
  });

  group('requests', () {
    test('only the mentors that changed go with the dates', () {
      final draft = SubgroupScheduleDraft.of(
        _byDates(dates: [_day(1), _day(2)], mentors: {_day(1): 7, _day(2): 7}),
      );
      final plan = draft
          .copyWith(lessons: draft.lessons.toggle(_day(2), 12))
          .datesPlan;
      expect(plan.toJson()['lessonMentors'], [
        {'date': formatApiDate(_day(2)), 'mentorId': 12},
      ]);
    });

    test('days of the week and the term, a reason only when there is one', () {
      final plan = SubgroupWeekPlan(
        days: const {Weekday.friday, Weekday.monday, Weekday.sunday},
        start: const TimeOfDay(hour: 9, minute: 0),
        end: const TimeOfDay(hour: 10, minute: 30),
        from: DateTime(2027, 2),
        to: DateTime(2027, 5, 31),
      );
      expect(plan.toJson(), {
        'lessonDays': '1,5,7',
        'lessonStartTime': '09:00',
        'lessonEndTime': '10:30',
        'startDate': '2027-02-01',
        'endDate': '2027-05-31',
      });
    });

    test('the lessons and the term are sent to their own routes', () async {
      final adapter = FakeHttpAdapter.json({
        'data': {'choiceRequired': false},
      });
      final repository = CohortsRepository(fakeDio(adapter));
      await repository.reschedule(
        4,
        120,
        SubgroupWeekPlan(
          days: const {Weekday.monday},
          start: const TimeOfDay(hour: 9, minute: 0),
          end: const TimeOfDay(hour: 10, minute: 0),
          from: DateTime(2027, 2),
          to: DateTime(2027, 3),
          reason: 'ошибка в сроке',
        ),
      );
      await repository.setBillingStart(4, DateTime(2027, 1, 20), months: 9);
      await repository.activationPreview(4);
      await repository.activate(4);

      final [week, billing, preview, activate] = adapter.requests;
      expect(week.method, 'PUT');
      expect(week.path, '/ClusterGroup/4/subgroups/120/reschedule');
      expect((week.data as Map)['reason'], 'ошибка в сроке');
      expect((week.data as Map)['confirmMentorConflicts'], isFalse);
      expect(billing.path, '/ClusterGroup/4/billing-start');
      expect(billing.data, {'billingStartDate': '2027-01-20', 'months': 9});
      expect(preview.path, '/ClusterGroup/4/activation-preview');
      expect(activate.method, 'POST');
      expect(activate.queryParameters, isEmpty);
    });

    test('who taught comes page by page', () async {
      final adapter = FakeHttpAdapter.json({
        'pageNumber': 2,
        'pageSize': 12,
        'totalPages': 3,
        'totalRecords': 30,
        'data': [
          {
            'lessonId': 9055,
            'date': '2026-11-05T00:00:00Z',
            'mentorName': 'Каримов А.',
            'mentorInCurrentTeam': false,
            'isHeld': true,
          },
          {'lessonId': 9051, 'date': '2026-11-03T00:00:00Z'},
        ],
      });
      final page = await CohortsRepository(fakeDio(adapter))
          .getLessonHistory(4, 120, pageNumber: 2, pageSize: 12);
      expect(
        adapter.requests.single.path,
        '/ClusterGroup/4/subgroups/120/lesson-history',
      );
      expect(adapter.requests.single.queryParameters, {
        'pageNumber': 2,
        'pageSize': 12,
      });
      final [first, second] = page.data;
      expect(first.mentorName, 'Каримов А.');
      expect(first.mentorInTeam, isFalse);
      expect(first.held, isTrue);
      expect(second.mentorName, isNull);
      expect(second.held, isFalse);
    });
  });

  test('the answer says who got the days nobody was picked for', () {
    final monday = DateTime(2027, 2);
    final friday = DateTime(2027, 2, 5);
    final result = LessonDatesResult.of(
      SubgroupDatesPlan(
        lessons: LessonDatesPick(
          dates: {monday, friday},
          mentorByDate: {monday: 7},
        ),
        start: const TimeOfDay(hour: 9, minute: 0),
        end: const TimeOfDay(hour: 10, minute: 0),
      ),
      {
        'lessonMentors': [
          {
            'date': '2027-02-05T00:00:00Z',
            'mentorId': 12,
            'mentorName': 'Рахим',
          },
          {'date': '2027-02-01T00:00:00Z', 'mentorId': 7, 'mentorName': 'Али'},
        ],
        'keptDatesWithData': ['2027-01-29T00:00:00Z'],
        'mentorConflicts': <Object>[],
      },
    );
    expect(result.autoCount, 1);
    expect(result.keptCount, 1);
    expect(result.hasNews, isTrue);
    expect(result.byMentor.map((mentor) => mentor.name), ['Рахим', 'Али']);
    expect(result.byMentor.last.dates, [monday]);
    expect(const LessonDatesResult().hasNews, isFalse);
  });
}
