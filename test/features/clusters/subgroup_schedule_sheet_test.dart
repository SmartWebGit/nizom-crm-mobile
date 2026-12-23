import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_pick.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/lesson_dates_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_expired_notice.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_lessons_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_schedule_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_tg.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';

import '../../support/app_fonts.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';
import 'support/cluster_samples.dart';

final _l10n = AppLocalizationsRu();

DateTime _day(int offset) {
  final today = parseDate(dushanbeToday())!;
  return DateTime(today.year, today.month, today.day + offset);
}

String _iso(DateTime day) => '${formatApiDate(day)}T00:00:00Z';

/// A subgroup on Mondays and Wednesdays whose term is over.
Map<String, dynamic> _expired() => {
  ...subgroupJson(120, 'Физика', expired: true),
  'startDate': _iso(_day(-60)),
  'endDate': _iso(_day(-3)),
};

/// A subgroup on picked dates with a block that still has a lesson.
Map<String, dynamic> _dated() => {
  ...subgroupJson(120, 'Физика'),
  'useExplicitLessonDates': true,
  'lessonDates': [_iso(_day(1)), _iso(_day(2))],
  'lessonMentors': [
    {'date': _iso(_day(1)), 'mentorId': 7, 'mentorName': 'Каримов А.'},
    {'date': _iso(_day(2)), 'mentorId': 12, 'mentorName': 'Рахим М.'},
  ],
  'startDate': _iso(_day(-10)),
  'endDate': _iso(_day(2)),
  'currentLessonBlock': {
    'name': 'Блок 1',
    'to': _iso(_day(2)),
    'lessonsLeft': 2,
  },
};

Map<String, dynamic> _cohort() => {
  ...clusterJson(),
  'startDate': _iso(_day(-60)),
  'endDate': _iso(_day(200)),
};

Future<FakeHttpAdapter> _pump(
  WidgetTester tester,
  Widget Function(BuildContext context) build, {
  required Map<String, dynamic> subgroup,
  Object? Function(RequestOptions put)? onPut,
  bool Function(RequestOptions get)? fails,
  Role role = Role.admin,
  bool readOnly = false,
  Locale locale = AppLocales.ru,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 1100);
  addTearDown(tester.view.reset);
  final adapter = FakeHttpAdapter((request) async {
    if (request.method == 'PUT') {
      final answer = onPut?.call(request) ?? {'statusCode': 200};
      return answer is ResponseBody ? answer : jsonBody(answer);
    }
    return jsonBody({
      'data': request.path.contains('/subgroups/') ? subgroup : _cohort(),
    }, statusCode: fails?.call(request) ?? false ? 500 : 200);
  });
  await pumpApp(
    tester,
    Builder(builder: build),
    locale: locale,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(readOnly),
      currentRoleProvider.overrideWithValue(role),
    ],
  );
  return adapter;
}

Widget _scheduleButton(BuildContext context) => TextButton(
  onPressed: () => SubgroupScheduleSheet.show(
    context,
    cohortId: 4,
    subgroupId: 120,
    name: 'Физика',
  ),
  child: const Text('open'),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a term that is over is extended to the end of the group', (
    tester,
  ) async {
    final adapter = await _pump(tester, _scheduleButton, subgroup: _expired());
    await _tap(tester, find.text('open'));

    expect(find.text(_l10n.clustersSubgroupTerm), findsOneWidget);
    expect(
      find.text('${formatDate(_day(-60))} — ${formatDate(_day(200))}'),
      findsOneWidget,
    );
    await _tap(tester, find.text(_l10n.studentSaveSubmit));

    final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.path, '/ClusterGroup/4/subgroups/120/reschedule');
    expect(put.data, {
      'lessonDays': '1,3',
      'lessonStartTime': '14:00',
      'lessonEndTime': '15:30',
      'startDate': formatApiDate(_day(-60)),
      'endDate': formatApiDate(_day(200)),
      'confirmMentorConflicts': false,
    });
    expect(find.text(_l10n.clustersScheduleSaved), findsOneWidget);
  });

  for (final (failed, inPath) in [
    ('the schedule', '/subgroups/'),
    ('the cluster group', '/ClusterGroup/4'),
  ]) {
    testWidgets('"Retry" asks again for what did not load: $failed', (
      tester,
    ) async {
      var broken = true;
      await _pump(
        tester,
        _scheduleButton,
        subgroup: _expired(),
        fails: (get) =>
            broken &&
            (inPath.startsWith('/sub')
                ? get.path.contains(inPath)
                : get.path.endsWith(inPath)),
      );
      await _tap(tester, find.text('open'));
      expect(find.text(_l10n.clustersSubgroupTerm), findsNothing);

      broken = false;
      await _tap(tester, find.text(_l10n.retry));
      expect(find.text(_l10n.clustersSubgroupTerm), findsOneWidget);
    });
  }

  testWidgets('switching to dates says so and asks for a date', (tester) async {
    final adapter = await _pump(tester, _scheduleButton, subgroup: _expired());
    await _tap(tester, find.text('open'));
    expect(find.text(_l10n.clustersScheduleToDates), findsNothing);

    await _tap(tester, find.text(_l10n.clusterByDates));
    expect(find.text(_l10n.clustersScheduleToDates), findsOneWidget);
    await _tap(tester, find.text(_l10n.studentSaveSubmit));
    expect(find.text(_l10n.clustersSubgroupDatesMissing), findsOneWidget);
    expect(adapter.requests.where((r) => r.method == 'PUT'), isEmpty);
  });

  testWidgets('a busy mentor is asked about, and "no" keeps the form open', (
    tester,
  ) async {
    final adapter = await _pump(
      tester,
      _scheduleButton,
      subgroup: _expired(),
      onPut: (put) => (put.data as Map)['confirmMentorConflicts'] == true
          ? {'statusCode': 200}
          : jsonBody({'code': 'MENTOR_TIME_CONFLICT'}, statusCode: 409),
    );
    // The button spins under the question, so nothing settles until it is answered.
    Future<void> save() async {
      await tester.ensureVisible(find.text(_l10n.studentSaveSubmit));
      await tester.tap(find.text(_l10n.studentSaveSubmit));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text(_l10n.mentorConflictTitle), findsOneWidget);
    }

    await _tap(tester, find.text('open'));
    await save();
    await tester.tap(find.text(_l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.clustersSubgroupTerm), findsOneWidget);
    expect(find.text(_l10n.clustersScheduleSaved), findsNothing);

    await save();
    await tester.tap(find.text(_l10n.mentorConflictConfirm));
    await tester.pumpAndSettle();
    expect(
      adapter.requests.where((r) => r.method == 'PUT').length,
      3,
      reason: 'refused, refused again, then confirmed',
    );
    expect(find.text(_l10n.clustersScheduleSaved), findsOneWidget);
  });

  testWidgets('the server may ask why the past changes; a manager answers', (
    tester,
  ) async {
    final adapter = await _pump(
      tester,
      _scheduleButton,
      subgroup: _expired(),
      role: Role.manager,
      onPut: (put) => (put.data as Map).containsKey('reason')
          ? {'statusCode': 200}
          : jsonBody({'code': 'PAST_EDIT_REASON_REQUIRED'}, statusCode: 400),
    );
    await _tap(tester, find.text('open'));
    expect(find.text(_l10n.pastEditReasonLabel), findsNothing);
    await _tap(tester, find.text(_l10n.studentSaveSubmit));
    expect(find.text(_l10n.pastEditReasonLabel), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'ошиблись в сроке');
    await _tap(tester, find.text(_l10n.studentSaveSubmit));
    final put = adapter.requests.where((r) => r.method == 'PUT').last;
    expect((put.data as Map)['reason'], 'ошиблись в сроке');
    expect(find.text(_l10n.clustersScheduleSaved), findsOneWidget);
  });

  testWidgets('dates shared out by the server are shown by mentor', (
    tester,
  ) async {
    final adapter = await _pump(
      tester,
      _scheduleButton,
      subgroup: {..._dated(), 'lessonMentors': <Object>[]},
      onPut: (_) => {
        'data': {
          'lessonMentors': [
            {'date': _iso(_day(1)), 'mentorId': 7, 'mentorName': 'Каримов А.'},
            {'date': _iso(_day(2)), 'mentorId': 12, 'mentorName': 'Рахим М.'},
          ],
        },
      },
    );
    await _tap(tester, find.text('open'));
    expect(find.byType(AppSwitch), findsNothing, reason: 'no later dates');
    await _tap(tester, find.text(_l10n.studentSaveSubmit));

    final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.path, '/ClusterGroup/4/subgroups/120/lesson-dates');
    expect((put.data as Map).containsKey('lessonMentors'), isFalse);
    expect(find.text(_l10n.clustersDatesMentorsTitle), findsOneWidget);
    expect(find.text('Каримов А.'), findsOneWidget);
    expect(find.text(_l10n.clustersDatesShared(2)), findsOneWidget);
  });

  testWidgets('in Tajik the form fits a narrow phone', (tester) async {
    final tajik = AppLocalizationsTg();
    await _pump(
      tester,
      _scheduleButton,
      subgroup: _expired(),
      locale: AppLocales.tg,
    );
    await _tap(tester, find.text('open'));
    expect(find.text(tajik.clustersScheduleByWeekdays), findsOneWidget);
    await _tap(tester, find.text(tajik.clusterByDates));
    expect(tester.takeException(), isNull);
  });

  group('the calendar of lesson dates', () {
    const mentors = [
      GroupMentor(id: 7, fullName: 'Каримов Али'),
      GroupMentor(id: 12, fullName: 'Рахим Мурод'),
    ];
    final first = DateTime(2027, 2);
    final last = DateTime(2027, 3, 31);

    Future<LessonDatesPick? Function()> open(
      WidgetTester tester, {
      LessonDatesPick initial = const LessonDatesPick(),
      List<GroupMentor> team = mentors,
    }) async {
      LessonDatesPick? picked;
      await _pump(
        tester,
        (context) => TextButton(
          onPressed: () async => picked = await LessonDatesSheet.show(
            context,
            initial: initial,
            first: first,
            last: last,
            mentors: team,
          ),
          child: const Text('open'),
        ),
        subgroup: _dated(),
      );
      await _tap(tester, find.text('open'));
      return () => picked;
    }

    testWidgets('days go to the mentor in hand, the rest are auto', (
      tester,
    ) async {
      final picked = await open(tester);
      await _tap(tester, find.text('10'));
      expect(find.text('${_l10n.clustersMentorAuto} · 1'), findsOneWidget);

      await _tap(tester, find.text('Рахим Мурод · 0'));
      await _tap(tester, find.text('11'));
      await _tap(tester, find.text('12'));
      expect(find.text('Рахим Мурод · 2'), findsOneWidget);

      await _tap(tester, find.text(_l10n.clustersDatesDone(3)));
      expect(picked()!.dates, {
        DateTime(2027, 2, 10),
        DateTime(2027, 2, 11),
        DateTime(2027, 2, 12),
      });
      expect(picked()!.mentorByDate, {
        DateTime(2027, 2, 11): 12,
        DateTime(2027, 2, 12): 12,
      });
    });

    testWidgets('a weekday key takes all such days of the month', (
      tester,
    ) async {
      final picked = await open(tester, team: mentors.take(1).toList());
      expect(find.textContaining(_l10n.clustersMentorAuto), findsNothing);
      final monday = find.text(_l10n.dayMon).last;
      await _tap(tester, monday);
      expect(find.text(_l10n.clustersDatesDone(4)), findsOneWidget);
      await _tap(tester, monday);
      expect(find.text(_l10n.clustersDatesDone(0)), findsOneWidget);
      await _tap(tester, monday);
      await _tap(tester, find.text(_l10n.clustersDatesDone(4)));
      expect(picked()!.sorted, [
        for (final day in [1, 8, 15, 22]) DateTime(2027, 2, day),
      ]);
    });
  });

  group('no new lesson dates', () {
    const notice = SubgroupExpiredNotice(
      cohortId: 4,
      subgroupId: 120,
      name: 'Физика',
    );

    testWidgets('the staff extend the term from the notice', (tester) async {
      await _pump(tester, (_) => notice, subgroup: _expired());
      expect(
        find.text(_l10n.clustersExpiredTitle(formatDate(_day(-3)))),
        findsOneWidget,
      );
      await _tap(tester, find.text(_l10n.clustersExtendTerm));
      expect(find.text(_l10n.clustersSubgroupTerm), findsOneWidget);
    });

    testWidgets('a mentor is told who sets the dates', (tester) async {
      await _pump(
        tester,
        (_) => notice,
        subgroup: _expired(),
        role: Role.mentor,
      );
      expect(find.text(_l10n.clustersExpiredAskStaff), findsOneWidget);
      expect(find.byType(AppButton), findsNothing);
    });

    testWidgets('nothing while there are lessons ahead', (tester) async {
      await _pump(tester, (_) => notice, subgroup: _dated());
      expect(find.byType(AppButton), findsNothing);
      expect(find.textContaining('Новых дат'), findsNothing);
    });
  });

  testWidgets('who taught: the names stay after the team changed', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 900);
    addTearDown(tester.view.reset);
    final adapter = FakeHttpAdapter.json({
      'pageNumber': 1,
      'totalPages': 1,
      'totalRecords': 2,
      'data': [
        {
          'lessonId': 2,
          'date': '2026-11-05T00:00:00Z',
          'mentorName': 'Саидов Б.',
          'mentorInCurrentTeam': false,
          'isHeld': true,
        },
        {'lessonId': 1, 'date': '2026-11-03T00:00:00Z', 'isHeld': false},
      ],
    });
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () =>
              SubgroupLessonsSheet.show(context, cohortId: 4, subgroupId: 120),
          child: const Text('open'),
        ),
      ),
      overrides: [dioProvider.overrideWithValue(fakeDio(adapter))],
    );
    await _tap(tester, find.text('open'));
    expect(find.text('Саидов Б.'), findsOneWidget);
    expect(
      find.text('05.11.2026 · ${_l10n.clustersMentorNotInTeam}'),
      findsOneWidget,
    );
    expect(find.text(_l10n.clustersWhoTaughtNobody), findsOneWidget);
    expect(find.text(_l10n.journalLessonHeld), findsOneWidget);
    expect(find.text(_l10n.journalNotMarked), findsOneWidget);
  });
}
