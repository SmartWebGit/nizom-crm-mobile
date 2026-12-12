import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/group_detail_screen.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/count_badge.dart';

import '../../support/app_fonts.dart';
import '../journal/support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

final _group = Group(
  id: 5,
  name: 'Английский B1',
  mentor: const GroupMentor(id: 1, fullName: 'Нигина Одинаева'),
  lessonDays: const {},
  endDate: DateTime(2027, 1, 20),
  lessonStartTime: '14:00',
  lessonEndTime: '15:30',
  currentWeek: 9,
  totalWeeks: 16,
  currentStudentsCount: 1,
  isCluster: false,
  courseName: 'General English',
  status: GroupStatus.active,
);

/// The sample month with a topic and homework on the first lesson, as the month grid sends them.
JournalMonthGrid _gridWithTopics() {
  final json = sampleMonthJson();
  final lessons = json['lessons'] as List<Object?>;
  (lessons.first! as Map<String, Object?>)
    ..['topic'] = 'Present Perfect'
    ..['homework'] = 'Упр. 3';
  return JournalMonthGrid.fromJson(json);
}

Future<void> _pump(
  WidgetTester tester,
  Role role, {
  FakeJournalRepository? journal,
  List<Override> extra = const [],
  Group? group,
}) async {
  // A narrow phone with a long page, so every block is built.
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 1400);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentRoleProvider.overrideWithValue(role),
        dioProvider.overrideWithValue(Dio()),
        journalRepositoryProvider.overrideWithValue(
          journal ?? FakeJournalRepository(),
        ),
        groupDetailProvider.overrideWith((ref, id) async => group ?? _group),
        groupStudentsProvider.overrideWith(
          (ref, id) async => [
            GroupStudent(
              studentId: 3,
              fullName: 'Шарипов Рустам',
              joinDate: DateTime(2026, 9, 4),
            ),
          ],
        ),
        groupLeftStudentsProvider.overrideWith(
          (ref, id) async => [
            LeftGroupStudent(
              studentId: 4,
              fullName: 'Каримова Мадина',
              leftDate: DateTime(2026, 10, 3),
              leftReason: 'Переезд',
            ),
          ],
        ),
        ...extra,
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        home: const GroupDetailScreen(groupId: 5),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('header, course card, tabs with plain counts', (tester) async {
    await _pump(tester, Role.mentor);

    expect(find.text(_l10n.groupBadgeActive), findsOneWidget);
    expect(find.text('Английский B1'), findsOneWidget);
    // A mentor does not see their own name.
    expect(find.textContaining('Нигина'), findsNothing);
    expect(find.text(_l10n.groupProgress), findsOneWidget);
    // With the app's font the title and "week … until …" share one line on a narrow phone.
    expect(
      tester.getSize(find.textContaining('Неделя 9 из 16')).height,
      lessThanOrEqualTo(tester.getSize(find.text(_l10n.groupProgress)).height),
    );
    expect(find.text('${_l10n.groupTabStudents} · 1'), findsOneWidget);
    expect(find.text('${_l10n.groupTabLeft} · 1'), findsOneWidget);
    expect(find.byType(CountBadge), findsNothing);
    expect(find.text('Шарипов Рустам'), findsOneWidget);
    expect(find.byTooltip(_l10n.groupEditTitle), findsNothing);
    expect(find.byTooltip(_l10n.groupMoreActions), findsNothing);

    // The row of tabs scrolls sideways when the words are long.
    await tester.ensureVisible(find.text('${_l10n.groupTabLeft} · 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('${_l10n.groupTabLeft} · 1'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Переезд'), findsOneWidget);
    expect(find.textContaining('в группе до'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('staff also see who teaches', (tester) async {
    await _pump(tester, Role.admin);

    expect(find.text('Нигина Одинаева'), findsOneWidget);
    expect(find.byTooltip(_l10n.groupEditTitle), findsOneWidget);
    expect(find.byTooltip(_l10n.groupMoreActions), findsOneWidget);
  });

  testWidgets('a student sees their own lessons and the rating by points', (
    tester,
  ) async {
    await _pump(
      tester,
      Role.student,
      journal: FakeJournalRepository(monthGrid: _gridWithTopics()),
      extra: [selfStudentIdProvider.overrideWithValue(1)],
    );

    // The class list and the left students are not the student's; the journal opens read only.
    expect(find.text(_l10n.journalTitle), findsOneWidget);
    expect(find.textContaining(_l10n.groupTabStudents), findsNothing);
    expect(find.textContaining(_l10n.groupTabLeft), findsNothing);

    // The month's lessons from the journal with topic and homework; the group's name is only in
    // the header.
    expect(find.text(_l10n.groupMyLessons), findsOneWidget);
    // Labelled: no section title says it is the homework.
    expect(find.text(_l10n.journalHomeworkLine('Упр. 3')), findsOneWidget);
    expect(find.text('Английский B1'), findsOneWidget);
    expect(
      find.text(_l10n.studentLessonTopic('Present Perfect')),
      findsOneWidget,
    );
    expect(find.text('FL-01'), findsNothing);

    // The rating: places and points, no one's attendance; the own row is selected.
    expect(find.text(_l10n.groupTabRating), findsOneWidget);
    expect(find.text(_l10n.groupColAttendance), findsNothing);
    expect(find.text(_l10n.groupNoMisses), findsNothing);
    final own = tester.widget<AppTile>(
      find.ancestor(
        of: find.text('Шарипов Рустам'),
        matching: find.byType(AppTile),
      ),
    );
    expect(own.state, TileState.selected);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a finished group keeps its journal, lessons and rating', (
    tester,
  ) async {
    // The server opens the journal to a student who has not left, whatever the group's status.
    await _pump(
      tester,
      Role.student,
      group: _group.copyWith(status: GroupStatus.completed),
      extra: [selfStudentIdProvider.overrideWithValue(1)],
    );
    expect(find.text(_l10n.journalTitle), findsOneWidget);
    expect(find.text(_l10n.groupMyLessons), findsOneWidget);
    expect(find.text(_l10n.groupTabRating), findsOneWidget);
    expect(find.text(_l10n.groupNotStartedTitle), findsNothing);
  });

  testWidgets('a group not started has no journal for a student', (
    tester,
  ) async {
    for (final status in [GroupStatus.inactive, null]) {
      // A fresh scope each time: the overrides of a living one do not change.
      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        Role.student,
        group: _group.copyWith(status: status),
        extra: [selfStudentIdProvider.overrideWithValue(1)],
      );
      expect(find.text(_l10n.journalTitle), findsNothing, reason: '$status');
      // "My lessons" and the rating read the journal too: a calm card says why there is nothing;
      // for a status the app does not know, nothing is guessed.
      expect(find.text(_l10n.groupMyLessons), findsNothing, reason: '$status');
      expect(find.text(_l10n.groupTabRating), findsNothing, reason: '$status');
      expect(
        find.text(_l10n.groupNotStartedTitle),
        status == GroupStatus.inactive ? findsOneWidget : findsNothing,
        reason: '$status',
      );
    }
  });

  testWidgets('a group not started yet says so to a student, not "inactive"', (
    tester,
  ) async {
    await _pump(
      tester,
      Role.student,
      group: _group.copyWith(status: GroupStatus.inactive),
      extra: [selfStudentIdProvider.overrideWithValue(1)],
    );
    expect(find.text(_l10n.groupBadgeNotStarted), findsOneWidget);
    expect(find.text(_l10n.groupBadgeInactive), findsNothing);
  });

  testWidgets('staff still see "inactive"', (tester) async {
    await _pump(
      tester,
      Role.admin,
      group: _group.copyWith(status: GroupStatus.inactive),
    );
    expect(find.text(_l10n.groupBadgeInactive), findsOneWidget);
  });
}
