import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/group_student_screen.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../journal/support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

Future<void> _pump(WidgetTester tester, Role role, {int studentId = 1}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 1000);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentRoleProvider.overrideWithValue(role),
        dioProvider.overrideWithValue(Dio()),
        journalRepositoryProvider.overrideWithValue(
          FakeJournalRepository(
            months: [JournalMonth.currentInDushanbe()],
            monthGrid: JournalMonthGrid.fromJson(sampleMonthJson()),
          ),
        ),
        groupDetailProvider.overrideWith(
          (ref, id) async => throw Exception('the name is not needed here'),
        ),
        groupStudentsProvider.overrideWith(
          (ref, id) async => [
            GroupStudent(
              studentId: 1,
              fullName: 'Шарипов Рустам',
              joinDate: DateTime(2026, 9, 4),
            ),
          ],
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        home: GroupStudentScreen(groupId: 5, studentId: studentId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a mentor sees the numbers of the month and the lessons', (
    tester,
  ) async {
    await _pump(tester, Role.mentor);

    expect(find.text('Шарипов Рустам'), findsOneWidget);
    expect(find.text(_l10n.studentCardNumbers), findsOneWidget);
    // The sample month: present once (8), the other lesson not marked.
    expect(find.text('100%'), findsOneWidget);
    expect(find.text(_l10n.attendancePresent), findsOneWidget);
    expect(find.text('Молодец'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a student does not see another student', (tester) async {
    await _pump(tester, Role.student);

    expect(find.text('Шарипов Рустам'), findsNothing);
    expect(find.text(_l10n.studentCardNotFound), findsOneWidget);
  });

  testWidgets('a student who is not in the group says so', (tester) async {
    await _pump(tester, Role.mentor, studentId: 99);

    expect(find.text(_l10n.studentCardNotFound), findsOneWidget);
  });
}
