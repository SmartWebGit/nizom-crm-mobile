import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_export_period.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_body.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_export_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import 'support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

JournalLesson _lesson({
  int? mentorId = 7,
  int? scheduledMentorId = 7,
  String? scheduledMentorName = 'Каримов А.',
  bool isUnplanned = false,
}) => JournalLesson.fromJson({
  'id': 10,
  'lessonDate': '2000-01-10',
  'dayOfWeek': 1,
  'lessonType': 0,
  'status': 0,
  'canEdit': true,
  'canSetHeld': true,
  'mentorId': mentorId,
  'scheduledMentorId': scheduledMentorId,
  'scheduledMentorName': scheduledMentorName,
  'isUnplanned': isUnplanned,
});

Widget _app(
  Widget home,
  FakeJournalRepository repo, {
  Role role = Role.mentor,
}) => ProviderScope(
  overrides: [
    journalRepositoryProvider.overrideWithValue(repo),
    currentRoleProvider.overrideWithValue(role),
    isReadOnlyProvider.overrideWithValue(false),
  ],
  child: MaterialApp(
    theme: AppTheme.light,
    locale: AppLocales.ru,
    supportedLocales: AppLocales.supported,
    localizationsDelegates: AppLocales.delegates,
    home: Scaffold(body: home),
  ),
);

void main() {
  group('JournalExportPeriod', () {
    test('starts with the month on screen, 1st to its last day', () {
      final leap = JournalExportPeriod.ofMonth(const JournalMonth(2028, 2));
      expect(leap.from, DateTime(2028, 2));
      expect(leap.to, DateTime(2028, 2, 29));
      final december = JournalExportPeriod.ofMonth(
        const JournalMonth(2026, 12),
      );
      expect(december.to, DateTime(2026, 12, 31));
      expect(december.error, isNull);
    });

    test('"from" after "to" and more than a year are refused', () {
      expect(
        JournalExportPeriod(
          from: DateTime(2026, 10, 11),
          to: DateTime(2026, 10, 10),
        ).error,
        JournalExportPeriodError.fromAfterTo,
      );
      expect(
        JournalExportPeriod(from: DateTime(2026), to: DateTime(2027)).error,
        JournalExportPeriodError.tooLong,
      );
      expect(
        JournalExportPeriod(
          from: DateTime(2026),
          to: DateTime(2026, 12, 31),
        ).error,
        isNull,
      );
      expect(
        JournalExportPeriod(
          from: DateTime(2026, 10, 4),
          to: DateTime(2026, 10, 4),
        ).error,
        isNull,
      );
    });

    test('the shared file is named by the period', () {
      expect(
        JournalExportPeriod(
          from: DateTime(2026, 10, 4),
          to: DateTime(2026, 10, 10),
        ).fileName,
        'journal_2026-10-04_2026-10-10.xlsx',
      );
    });
  });

  group('exportJournal', () {
    test('posts the group and the period and returns the file', () async {
      final adapter = FakeHttpAdapter(
        (_) async => ResponseBody.fromBytes([0x50, 0x4B, 0x03, 0x04], 200),
      );
      final bytes = await JournalRepository(fakeDio(adapter)).exportJournal(
        21,
        from: DateTime(2026, 10, 4),
        to: DateTime(2026, 10, 10),
      );

      expect(bytes, [0x50, 0x4B, 0x03, 0x04]);
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/Export/journal');
      expect(request.responseType, ResponseType.bytes);
      expect(request.data, {
        'filter': {'groupId': 21, 'from': '2026-10-04', 'to': '2026-10-10'},
      });
    });

    test('a period without lessons is notFound', () async {
      final adapter = FakeHttpAdapter.json({'message': 'x'}, statusCode: 404);
      await expectLater(
        JournalRepository(fakeDio(adapter)).exportJournal(
          21,
          from: DateTime(2026, 10, 4),
          to: DateTime(2026, 10, 10),
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.notFound,
          ),
        ),
      );
    });
  });

  group('JournalLesson substitution', () {
    test('another teacher than the scheduled one is a substitution', () {
      expect(_lesson(mentorId: 9).isSubstituted, isTrue);
      expect(_lesson().isSubstituted, isFalse);
      // Old lessons and payloads without the fields: never a substitution.
      expect(_lesson(scheduledMentorId: null).isSubstituted, isFalse);
      expect(JournalLesson.fromJson({'id': 1}).isSubstituted, isFalse);
      expect(JournalLesson.fromJson({'id': 1}).isUnplanned, isFalse);
    });
  });

  group('the note on the day screen', () {
    Future<void> pumpDay(WidgetTester tester, JournalLesson lesson) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 1200);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          const SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: JournalDayBody(groupId: 1),
          ),
          FakeJournalRepository(lessons: [lesson]),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a substituted lesson names the scheduled teacher', (
      tester,
    ) async {
      await pumpDay(tester, _lesson(mentorId: 9));
      expect(
        find.text(_l10n.journalLessonSubstitution('Каримов А.')),
        findsOneWidget,
      );
      expect(find.text(_l10n.journalLessonUnplanned), findsNothing);
    });

    testWidgets('an unplanned lesson says so', (tester) async {
      await pumpDay(tester, _lesson(isUnplanned: true));
      expect(find.text(_l10n.journalLessonUnplanned), findsOneWidget);
      expect(
        find.text(_l10n.journalLessonSubstitution('Каримов А.')),
        findsNothing,
      );
    });

    testWidgets('a lesson by the schedule has no note', (tester) async {
      await pumpDay(tester, _lesson());
      expect(find.text(_l10n.journalLessonUnplanned), findsNothing);
      expect(find.textContaining('Каримов А.'), findsNothing);
    });
  });

  group('the export sheet', () {
    Future<FakeJournalRepository> pumpSheet(WidgetTester tester) async {
      final repo = FakeJournalRepository();
      await tester.pumpWidget(
        _app(
          const JournalExportSheet(groupId: 21, month: JournalMonth(2026, 10)),
          repo,
        ),
      );
      await tester.pumpAndSettle();
      return repo;
    }

    AppButton exportButton(WidgetTester tester) => tester.widget<AppButton>(
      find.widgetWithText(AppButton, _l10n.journalExportButton),
    );

    testWidgets('asks the server for the month on screen', (tester) async {
      final repo = await pumpSheet(tester)
        ..exportError = const ApiException(kind: ApiErrorKind.notFound);

      expect(find.text(_l10n.journalExportTitle), findsOneWidget);
      await tester.tap(find.text(_l10n.journalExportButton));
      await tester.pump();

      expect(repo.exportCalls.single, (
        21,
        DateTime(2026, 10),
        DateTime(2026, 10, 31),
      ));
      // A period without lessons says so, in its own words.
      expect(find.text(_l10n.journalExportEmpty), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('a lost connection is told like everywhere else', (
      tester,
    ) async {
      final repo = await pumpSheet(tester)
        ..exportError = const ApiException(kind: ApiErrorKind.noConnection);

      await tester.tap(find.text(_l10n.journalExportButton));
      await tester.pump();

      expect(repo.exportCalls, hasLength(1));
      expect(find.text(_l10n.journalExportEmpty), findsNothing);
      expect(exportButton(tester).onPressed, isNotNull);
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
