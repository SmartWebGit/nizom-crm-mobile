import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_schedule.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/groups_screen.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_card.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

import '../journal/support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

Group _group(int id, String name, {String days = '1,3'}) => Group.fromJson({
  'id': id,
  'name': name,
  'status': 0,
  'currentStudentsCount': 10,
  'currentWeek': 2,
  'totalWeeks': 8,
  'lessonDays': days,
  'lessonStartTime': '14:00:00',
  'lessonEndTime': '15:30:00',
});

class _Groups extends GroupsRepository {
  _Groups() : super(Dio());

  final List<GroupStatus?> asked = [];

  @override
  Future<PaginatedResponse<Group>> getPage({
    required int pageNumber,
    required int pageSize,
    String? name,
    GroupStatus? status,
    int? courseId,
    int? centerId,
  }) async {
    asked.add(status);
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

Future<_Groups> _pump(WidgetTester tester, Role role) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 900);
  addTearDown(tester.view.reset);

  final groups = _Groups();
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
    expect(find.byType(FilterOptionChip<int>), findsOneWidget);
    expect(find.text(_l10n.groupsAttendanceChip(50)), findsNothing);
    expect(find.text(_l10n.groupsSortNextShort), findsNothing);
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
