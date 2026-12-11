import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_outbox_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/screens/group_journal_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import 'support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

/// The journal screen with no connection.
Future<void> _pump(WidgetTester tester, Role role) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 1200);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        journalRepositoryProvider.overrideWithValue(
          FakeJournalRepository(lessons: [sampleLesson()]),
        ),
        currentRoleProvider.overrideWithValue(role),
        isReadOnlyProvider.overrideWithValue(false),
        isOnlineProvider.overrideWith((ref) => Stream.value(false)),
        journalOutboxCountProvider.overrideWithValue(0),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        home: const GroupJournalScreen(groupId: 1),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('offline, a mentor is told the marks wait in the phone', (
    tester,
  ) async {
    await _pump(tester, Role.mentor);

    expect(find.text(_l10n.journalOffline), findsOneWidget);
    expect(find.text(_l10n.journalQueueWaiting), findsOneWidget);
  });

  testWidgets('offline, a student is told only that the journal will update', (
    tester,
  ) async {
    await _pump(tester, Role.student);

    // A student marks nothing: no "we will save", no queue.
    expect(find.text(_l10n.journalOfflineViewer), findsOneWidget);
    expect(find.text(_l10n.journalOffline), findsNothing);
    expect(find.text(_l10n.journalQueueWaiting), findsNothing);
  });
}
