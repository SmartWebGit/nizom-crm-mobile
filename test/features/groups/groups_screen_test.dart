import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_schedule.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/groups_screen.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_card.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

import '../journal/support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

Group _group(
  int id,
  String name, {
  String days = '1,3',
  int status = 0,
  bool cluster = false,
}) => Group.fromJson({
  'id': id,
  'name': name,
  'status': status,
  'isCluster': cluster,
  'currentStudentsCount': 10,
  'currentWeek': 2,
  'totalWeeks': 8,
  'lessonDays': days,
  'lessonStartTime': '14:00:00',
  'lessonEndTime': '15:30:00',
});

class _Groups extends GroupsRepository {
  _Groups({this.mine = const []}) : super(Dio());

  final List<GroupStatus?> asked = [];

  /// What `GET /api/Group/my` answers.
  final List<Group> mine;
  int mineLoads = 0;

  /// The `mentorId` of each `getPage`, in order.
  final mentorsAsked = <int?>[];

  @override
  Future<List<Group>> getMy() async {
    mineLoads++;
    return mine;
  }

  @override
  Future<PaginatedResponse<Group>> getPage({
    required int pageNumber,
    required int pageSize,
    String? name,
    GroupStatus? status,
    int? courseId,
    int? mentorId,
    int? centerId,
  }) async {
    asked.add(status);
    mentorsAsked.add(mentorId);
    final data = status == GroupStatus.active
        ? [_group(1, 'Бета'), _group(2, 'Альфа', days: '2,4')]
        : <Group>[];
    return PaginatedResponse<Group>(
      pageNumber: 1,
      pageSize: pageSize,
      totalPages: 1,
      totalRecords: data.length,
      data: data,
    );
  }
}

Future<_Groups> _pump(
  WidgetTester tester,
  Role role, {
  List<Group> mine = const [],
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 900);
  addTearDown(tester.view.reset);

  final groups = _Groups(mine: mine);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentRoleProvider.overrideWithValue(role),
        dioProvider.overrideWithValue(Dio()),
        groupsRepositoryProvider.overrideWithValue(groups),
        journalRepositoryProvider.overrideWithValue(
          FakeJournalRepository(
            monthGrid: JournalMonthGrid.fromJson(sampleMonthJson()),
          ),
        ),
        courseOptionsProvider.overrideWith((ref) async => const []),
        mentorOptionsProvider.overrideWith(
          (ref) async => const [
            MentorOption(
              id: 17,
              fullName: 'Рустам Назаров',
              hasActiveContract: true,
            ),
          ],
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        home: const Scaffold(body: GroupsScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return groups;
}

void main() {
  testWidgets('a mentor: summary, attendance on the cards, folder tabs', (
    tester,
  ) async {
    final repo = await _pump(tester, Role.mentor);

    expect(find.text(_l10n.groupsMineTitle), findsOneWidget);
    // Sample month: one student came, one did not, the third has nothing: 50 %.
    expect(
      find.text(
        '${_l10n.studentsCount(20)} · ${_l10n.groupsAverageAttendance(50)}',
      ),
      findsOneWidget,
    );
    expect(find.text(_l10n.groupsAttendanceChip(50)), findsNWidgets(2));
    expect(find.text(_l10n.groupsJournalMissing), findsNWidgets(2));
    expect(find.byType(FilterOptionChip<int>), findsNothing);
    expect(repo.asked, [GroupStatus.active]);
    expect(find.byTooltip(_l10n.groupCreateTitle), findsNothing);

    await tester.ensureVisible(find.text(_l10n.groupsTabDone));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.groupsTabDone));
    await tester.pumpAndSettle();

    expect(repo.asked.last, GroupStatus.completed);
    expect(find.byType(GroupCard), findsNothing);
    expect(find.text(_l10n.groupsEmpty), findsOneWidget);
  });

  testWidgets('a mentor orders the list by name', (tester) async {
    await _pump(tester, Role.mentor);

    await tester.tap(find.text(_l10n.groupsSortNextShort));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.groupsSortName));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Альфа')).dy,
      lessThan(tester.getTopLeft(find.text('Бета')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('staff get the course filter and no journal numbers', (
    tester,
  ) async {
    await _pump(tester, Role.admin);

    expect(find.text(_l10n.navGroups), findsOneWidget);
    expect(find.byType(FilterOptionChip<int>), findsNWidgets(2));
    expect(find.text(_l10n.groupsAttendanceChip(50)), findsNothing);
    expect(find.text(_l10n.groupsSortNextShort), findsNothing);
    expect(find.byTooltip(_l10n.groupCreateTitle), findsOneWidget);
  });

  testWidgets('the mentor filter asks for that mentor\'s groups, names him on '
      'the chip, and picking him again clears it', (tester) async {
    final groups = await _pump(tester, Role.manager);

    await tester.tap(find.text(_l10n.filterMentor));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Рустам Назаров'));
    await tester.pumpAndSettle();

    expect(groups.mentorsAsked.last, 17);
    expect(find.text(_l10n.filterMentor), findsNothing);
    expect(find.text('Рустам Назаров'), findsOneWidget);

    await tester.tap(find.text('Рустам Назаров'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Рустам Назаров').last);
    await tester.pumpAndSettle();

    expect(groups.mentorsAsked.last, isNull);
    expect(find.text(_l10n.filterMentor), findsOneWidget);
  });

  testWidgets(
    'a student: one list of their groups with cluster subjects, no tabs',
    (tester) async {
      final repo = await _pump(
        tester,
        Role.student,
        mine: [
          _group(1, 'Завершённая', status: 2),
          _group(2, 'Математика', cluster: true),
          _group(3, 'Скоро', status: 1),
          _group(4, 'Английский'),
        ],
      );

      expect(find.text(_l10n.groupsMineTitle), findsOneWidget);
      // `/Group/paginated` has no cluster subjects: the student's list is `/Group/my`.
      expect(repo.asked, isEmpty);
      expect(repo.mineLoads, 1);
      expect(find.text(_l10n.groupsTabActive), findsNothing);
      expect(find.text(_l10n.groupsTabInactive), findsNothing);
      expect(find.byType(TextField), findsNothing);

      // Going ones by name, then the one not started yet, the finished one last.
      final names = tester
          .widgetList<GroupCard>(find.byType(GroupCard))
          .map((card) => card.group.name);
      expect(names, ['Английский', 'Математика', 'Скоро', 'Завершённая']);
      expect(find.text(_l10n.groupClusterSubgroup), findsWidgets);
      expect(find.text(_l10n.groupBadgeNotStarted), findsOneWidget);
    },
  );

  testWidgets('a student in no group is told so, not "nothing found"', (
    tester,
  ) async {
    await _pump(tester, Role.student);

    expect(find.text(_l10n.studentGroupsEmpty), findsOneWidget);
    expect(find.text(_l10n.groupsEmpty), findsNothing);
  });

  test('the next lesson: going on now, then another day', () {
    // Monday 14:30: the Monday group is going on.
    final group = _group(1, 'A');
    final during = GroupSchedule(group, DateTime(2026, 11, 23, 14, 30));
    expect(during.isNow, isTrue);
    expect(during.minutesToNext, 0);

    // Monday 16:00: the next one is on Wednesday at 14:00.
    final after = GroupSchedule(group, DateTime(2026, 11, 23, 16));
    expect(after.isNow, isFalse);
    expect(after.minutesToNext, 46 * 60);
  });
}
