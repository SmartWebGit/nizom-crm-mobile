import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/subjects/data/subjects_repository.dart';
import 'package:nizom_crm_mobile/features/subjects/presentation/screens/subjects_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

void main() {
  test('the repository uses the paths and bodies of the docs', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 200});
    final repository = SubjectsRepository(fakeDio(adapter));
    await repository.create(' Физика ');
    await repository.rename(5, 'Высшая математика');
    await repository.delete(5);
    expect(adapter.requests[0].path, '/Subject');
    expect(adapter.requests[0].data, {'name': 'Физика'});
    expect(adapter.requests[1].method, 'PUT');
    expect(adapter.requests[1].path, '/Subject/5');
    expect(adapter.requests[2].method, 'DELETE');
  });

  test('staff may open subjects; a mentor may not', () {
    expect(canAccessPath(Role.admin, AppRoutes.subjects), isTrue);
    expect(canAccessPath(Role.mentor, AppRoutes.subjects), isFalse);
  });

  Future<FakeHttpAdapter> pump(WidgetTester tester, Role role) async {
    final adapter = FakeHttpAdapter((options) async {
      if (options.method == 'GET') {
        return jsonBody({
          'statusCode': 200,
          'data': [
            {'id': 5, 'name': 'Математика', 'centerId': 3},
            {'id': 6, 'name': 'Физика', 'centerId': 3},
          ],
        });
      }
      return jsonBody({'statusCode': 201, 'data': null}, statusCode: 201);
    });
    await pumpApp(
      tester,
      const SubjectsScreen(),
      scaffold: false,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(role),
      ],
    );
    await tester.pumpAndSettle();
    return adapter;
  }

  testWidgets('lists the subjects and adds one', (tester) async {
    final adapter = await pump(tester, Role.manager);
    expect(find.text('Математика'), findsOneWidget);
    expect(find.text('2 предмета'), findsOneWidget);
    await tester.tap(find.byTooltip('Новый предмет'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(AppTextField), 'Химия');
    await tester.tap(find.widgetWithText(AppButton, 'Добавить предмет'));
    await tester.pumpAndSettle();
    final post = adapter.requests.singleWhere((r) => r.method == 'POST');
    expect(post.data, {'name': 'Химия'});
  });

  testWidgets('a super admin gets no "+": the server adds only to one\'s '
      'own branch', (tester) async {
    await pump(tester, Role.superAdmin);
    expect(find.text('Математика'), findsOneWidget);
    expect(find.byTooltip('Новый предмет'), findsNothing);
  });
}
