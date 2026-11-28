import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/group_detail_screen.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/count_badge.dart';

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

Future<void> _pump(WidgetTester tester, Role role) async {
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
        journalRepositoryProvider.overrideWithValue(FakeJournalRepository()),
        groupDetailProvider.overrideWith((ref, id) async => _group),
        groupStudentsProvider.overrideWith(
          (ref, id) async => [
            GroupStudent(
              studentId: 3,
              fullName: 'Шарипов Рустам',
              isLeft: false,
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

/// The app's own font: the test font is much wider and says nothing about line breaks.
Future<void> _loadAppFont() async {
  final loader = FontLoader('Onest');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/Onest-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadAppFont);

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
  });
}
