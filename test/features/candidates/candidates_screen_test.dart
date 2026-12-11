import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/screens/candidates_screen.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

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

Future<FakeHttpAdapter> _pump(WidgetTester tester, Role role) async {
  final adapter = FakeHttpAdapter((options) async {
    if (options.method == 'GET') return jsonBody(_list);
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
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Добавить заявку'));
    await tester.pumpAndSettle();

    final post = adapter.requests.firstWhere((r) => r.method == 'POST');
    expect(post.path, '/candidates/public');
    expect(post.data, {
      'centerId': 3,
      'fullName': 'Зарина Саидова',
      'phoneNumber': '+992900001111',
      'age': 15,
    });
    expect(find.text('Заявка добавлена'), findsOneWidget);
  });
}
