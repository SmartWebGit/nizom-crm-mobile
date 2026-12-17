import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/audit/data/audit_repository.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/audit_screen.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/login_log_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

final _action = {
  'id': '0HNPK0TVFGRQM:00000001',
  'occurredAt': '2026-10-27T18:43:12.415+05:00',
  'userId': 3,
  'userName': 'Али Каримов',
  'ipAddress': '185.12.34.56',
  'primary': {
    'id': 412,
    'entityType': 'Student',
    'entityId': '58',
    'entityName': 'Суман Хочиева',
    'action': 'Updated',
    'changes': [
      {'field': 'FullName', 'old': 'Суман', 'new': 'Суман Хочиева'},
    ],
  },
};

final _login = {
  'id': 12,
  'occurredAt': '2026-10-27T16:08:02.778556+05:00',
  'userId': 3,
  'userName': 'Али Каримов',
  'login': '939275557',
  'result': 'WrongPassword',
  'ipAddress': '185.120.1.10',
  'userAgent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0',
};

Map<String, dynamic> _page(List<Object> data) => {
  'data': data,
  'pageNumber': 1,
  'pageSize': 20,
  'totalPages': 1,
  'totalRecords': data.length,
};

void main() {
  final range = (from: DateTime(2026, 10), to: DateTime(2026, 10, 31));

  test('the repository sends the employee and the IP address', () async {
    final adapter = FakeHttpAdapter.json(_page([]));
    final repository = AuditRepository(fakeDio(adapter));

    await repository.actions(
      pageNumber: 1,
      pageSize: 20,
      range: range,
      userId: 3,
    );
    await repository.logins(
      pageNumber: 1,
      pageSize: 20,
      range: range,
      userId: 3,
      ipAddress: '185.120.1.10',
    );
    await repository.logins(pageNumber: 1, pageSize: 20, range: range);

    expect(adapter.requests[0].queryParameters['userId'], 3);
    expect(adapter.requests[1].queryParameters['userId'], 3);
    expect(adapter.requests[1].queryParameters['ipAddress'], '185.120.1.10');
    expect(adapter.requests[2].queryParameters.containsKey('userId'), isFalse);
    expect(
      adapter.requests[2].queryParameters.containsKey('ipAddress'),
      isFalse,
    );
  });

  Future<FakeHttpAdapter> pump(
    WidgetTester tester,
    Widget screen,
    Object row,
  ) async {
    final adapter = FakeHttpAdapter((_) async => jsonBody(_page([row])));
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      screen,
      scaffold: false,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        currentRoleProvider.overrideWithValue(Role.manager),
        centerIdFilterProvider.overrideWithValue(null),
      ],
    );
    return adapter;
  }

  testWidgets('the history narrows to one employee and lets go again', (
    tester,
  ) async {
    final adapter = await pump(tester, const AuditScreen(), _action);
    expect(
      adapter.requests.last.queryParameters.containsKey('userId'),
      isFalse,
    );

    await tester.tap(find.textContaining('Али Каримов'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.auditOnlyThisUser));
    await tester.pumpAndSettle();

    expect(adapter.requests.last.queryParameters['userId'], 3);
    // The chip names the employee, and the sheet is gone.
    expect(find.text(_l10n.auditOnlyThisUser), findsNothing);
    await tester.tap(find.text('Али Каримов').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.filterAll));
    await tester.pumpAndSettle();

    expect(
      adapter.requests.last.queryParameters.containsKey('userId'),
      isFalse,
    );
  });

  testWidgets('the login log narrows to what came from one IP address', (
    tester,
  ) async {
    final adapter = await pump(tester, const LoginLogScreen(), _login);

    await tester.tap(find.text('Али Каримов'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.auditOnlyThisUser), findsOneWidget);
    await tester.tap(find.text(_l10n.auditOnlyThisIp));
    await tester.pumpAndSettle();

    expect(adapter.requests.last.queryParameters['ipAddress'], '185.120.1.10');
    expect(
      adapter.requests.last.queryParameters.containsKey('userId'),
      isFalse,
    );
  });
}
