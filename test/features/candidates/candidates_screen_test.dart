import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidate_link_provider.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/screens/candidates_screen.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

final _list = {
  'pageNumber': 1,
  'pageSize': 12,
  'totalPages': 1,
  'totalRecords': 1,
  'data': [
    {
      'id': 77,
      'fullName': 'Фарход Ализода',
      'phoneNumber': '+992900002222',
      'parentPhoneNumber': '+992900003333',
      'age': 14,
      'courseName': 'Английский',
      'howFoundUs': 'Instagram',
      'status': 1,
      'createdAt': '2026-11-07T05:10:00+00:00',
    },
  ],
};

Future<FakeHttpAdapter> _pump(
  WidgetTester tester,
  Role role, {
  String webUrl = '',
  int statusCodeOfPatch = 200,
}) async {
  final adapter = FakeHttpAdapter((options) async {
    if (options.path.startsWith('/Audit/')) {
      return jsonBody({..._list, 'totalRecords': 0, 'data': <Object>[]});
    }
    if (options.method == 'GET') return jsonBody(_list);
    if (options.method == 'PATCH') {
      return jsonBody({
        'statusCode': statusCodeOfPatch,
      }, statusCode: statusCodeOfPatch);
    }
    return jsonBody({'statusCode': 200});
  });
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    const CandidatesScreen(),
    scaffold: false,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      currentUserProvider.overrideWithValue(
        AuthUser(id: '7', fullName: 'Нигина', role: role, centerId: '3'),
      ),
      isReadOnlyProvider.overrideWithValue(false),
      courseOptionsProvider.overrideWith((ref) async => const []),
      subscriptionStatusProvider.overrideWith((ref) async => null),
      webUrlProvider.overrideWithValue(webUrl),
    ],
  );
  await tester.pumpAndSettle();
  return adapter;
}

void main() {
  testWidgets('opens on the new ones; the status moves after the call', (
    tester,
  ) async {
    final adapter = await _pump(tester, Role.admin);

    expect(adapter.requests.first.queryParameters['status'], 1);
    expect(find.text('Фарход Ализода'), findsOneWidget);
    expect(find.text('Английский · 14 лет'), findsOneWidget);

    await tester.tap(find.text('Фарход Ализода'));
    await tester.pumpAndSettle();

    expect(find.text('Телефон родителя'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);

    await tester.tap(find.text('Связались'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
    await tester.pumpAndSettle();

    final patch = adapter.requests.firstWhere((r) => r.method == 'PATCH');
    expect(patch.path, '/candidates/77/status');
    expect(patch.data, {'status': 2});
    expect(find.text('Статус: Связались'), findsOneWidget);
  });

  testWidgets('a new application goes to the person\'s own branch', (
    tester,
  ) async {
    final adapter = await _pump(tester, Role.admin);

    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Зарина Саидова');
    await tester.enterText(fields.at(1), '+992 90 000-11-11');
    await tester.enterText(fields.at(3), '15');
    await tester.enterText(fields.at(4), 'Вт/Чт в 16:00');
    await tester.enterText(fields.at(5), 'друзья');
    await tester.pumpAndSettle();

    // The server is about to refuse an application without a level and a part of the day.
    await tester.tap(find.widgetWithText(AppButton, 'Добавить заявку'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.candidateLevelMissing), findsOneWidget);
    expect(find.text(_l10n.candidateTimeMissing), findsOneWidget);
    expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);

    await tester.tap(find.text(_l10n.knowledgeLevelBeginner));
    await tester.tap(find.text(_l10n.preferredTimeEvening));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.candidateLevelMissing), findsNothing);
    await tester.tap(find.widgetWithText(AppButton, 'Добавить заявку'));
    await tester.pumpAndSettle();

    final post = adapter.requests.firstWhere((r) => r.method == 'POST');
    expect(post.path, '/candidates/public');
    expect(post.data, {
      'centerId': 3,
      'fullName': 'Зарина Саидова',
      'phoneNumber': '+992900001111',
      'age': 15,
      'knowledgeLevel': 1,
      'preferredTime': 3,
      'lessonTime': 'Вт/Чт в 16:00',
      'howFoundUs': 'друзья',
    });
    expect(find.text('Заявка добавлена'), findsOneWidget);
  });

  testWidgets('an application becomes a student: the form is filled in, the '
      'status follows by itself', (tester) async {
    final adapter = await _pump(tester, Role.admin);

    await _convert(tester);

    final student = adapter.requests.firstWhere((r) => r.path == '/Student');
    final fields = Map.fromEntries((student.data as FormData).fields);
    expect(fields['FullName'], 'Фарход Ализода');
    expect(fields['PhoneNumber'], '+992900002222');
    expect(fields['Guardians[0].PhoneNumber'], '+992900003333');
    final patch = adapter.requests.firstWhere((r) => r.method == 'PATCH');
    expect(patch.path, '/candidates/77/status');
    expect(patch.data, {'status': CandidateStatus.converted.value});
    expect(find.text(_l10n.studentCreated), findsOneWidget);
  });

  testWidgets('the student is added but the status is not: the toast says '
      'what is left', (tester) async {
    await _pump(tester, Role.admin, statusCodeOfPatch: 500);

    await _convert(tester);

    expect(find.text(_l10n.candidateConvertStatusError), findsOneWidget);
  });

  testWidgets('closing the student\'s form leaves the application as it is', (
    tester,
  ) async {
    final adapter = await _pump(tester, Role.admin);

    await tester.tap(find.text('Фарход Ализода'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.candidateAddStudent));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.studentCreateTitle), findsOneWidget);
    await tester.tapAt(const Offset(200, 10));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.studentCreateTitle), findsNothing);
    expect(adapter.requests.where((r) => r.method != 'GET'), isEmpty);
  });

  testWidgets('the manager sees who changed the application', (tester) async {
    final adapter = await _pump(tester, Role.manager);

    await tester.tap(find.text('Фарход Ализода'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.auditTitle));
    await tester.pumpAndSettle();

    expect(adapter.requests.last.path, '/Audit/Candidate/77');
  });

  testWidgets('the admin has no history to open', (tester) async {
    await _pump(tester, Role.admin);
    await tester.tap(find.text('Фарход Ализода'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.auditTitle), findsNothing);
  });

  testWidgets('the link to the public form is copied for the own branch', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester, Role.admin, webUrl: 'https://web.example');

    await tester.tap(find.text(_l10n.candidateFormLink));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.candidateFormLinkCopy));
    await tester.pumpAndSettle();

    expect(copied, 'https://web.example/create/candidate/3');
    expect(find.text(_l10n.candidateFormLinkCopied), findsOneWidget);
  });

  testWidgets('a build that does not know the web offers no link', (
    tester,
  ) async {
    await _pump(tester, Role.admin);
    expect(find.text(_l10n.candidateFormLink), findsNothing);
  });
}

/// Opens the application, goes on to the student's form, picks the gender it does not know and
/// saves.
Future<void> _convert(WidgetTester tester) async {
  await tester.tap(find.text('Фарход Ализода'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(_l10n.candidateAddStudent));
  await tester.pumpAndSettle();
  await tester.tap(find.text(_l10n.genderMale));
  await tester.pumpAndSettle();
  final save = find.widgetWithText(AppButton, _l10n.studentCreateSubmit);
  await tester.ensureVisible(save);
  await tester.tap(save);
  await tester.pumpAndSettle();
}
