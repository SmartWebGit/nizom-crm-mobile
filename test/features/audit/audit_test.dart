import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/audit/data/audit_repository.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/audit_screen.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/export_logs_screen.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/login_log_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

Map<String, dynamic> _record({
  int id = 412,
  String type = 'Student',
  String entityId = '58',
  String action = 'Updated',
  List<Map<String, dynamic>> changes = const [],
}) => {
  'id': id,
  'entityType': type,
  'entityId': entityId,
  'entityName': 'Суман Хочиева',
  'owner': null,
  'action': action,
  'changes': changes,
};

final _action = {
  'id': '0HNPK0TVFGRQM:00000001',
  'occurredAt': '2026-10-27T18:43:12.415+05:00',
  'userName': 'Али Каримов',
  'centerName': 'Филиал Сино',
  'ipAddress': '185.12.34.56',
  'primary': _record(
    changes: [
      {'field': 'FullName', 'old': 'Суман', 'new': 'Суман Хочиева'},
      {'field': 'UpdatedAt', 'old': null, 'new': '2026-10-27T13:43:12'},
    ],
  ),
  'recordCount': 2,
  'records': [
    _record(id: 411, type: 'User', entityId: '77'),
    _record(
      changes: [
        {'field': 'FullName', 'old': 'Суман', 'new': 'Суман Хочиева'},
      ],
    ),
  ],
  'recordsTruncated': false,
};

final _exportLog = {
  'id': 31,
  'createdAt': '2026-10-27T15:42:10.123+05:00',
  'userName': 'Али Каримов',
  'userRole': 'Manager',
  'centerName': 'Филиал Сино',
  'exportType': 'students',
  'columns': ['fullName', 'phone', 'age'],
  'rowCount': 148,
};

final _login = {
  'id': 12,
  'occurredAt': '2026-10-27T16:08:02.778556+05:00',
  'userName': null,
  'login': '939275557',
  'result': 'UnknownUser',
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
  final l10n = AppLocalizationsRu();

  group('domain', () {
    test('an action keeps its main record and every record', () {
      final action = AuditAction.fromJson(_action);
      expect(action.id, '0HNPK0TVFGRQM:00000001');
      expect(action.primary.action, AuditActionKind.updated);
      expect(action.records, hasLength(2));
      expect(action.recordsTruncated, isFalse);
    });

    test('bookkeeping fields are hidden, a change reads as was → became', () {
      final record = AuditAction.fromJson(_action).primary;
      final changes = visibleAuditChanges(record);
      expect(changes.map((c) => c.field), ['FullName']);
      expect(
        auditChangeText(l10n, record.entityType, changes.single),
        'Суман → Суман Хочиева',
      );
    });

    test('values: yes / no, hidden, enums by their label', () {
      expect(
        auditValueText(l10n, 'Student', 'IsActive', true),
        l10n.auditValueYes,
      );
      expect(
        auditValueText(l10n, 'User', 'PasswordHash', '***'),
        l10n.auditValueHidden,
      );
      expect(
        auditValueText(l10n, 'Group', 'Status', 'Active'),
        l10n.auditEnum('ActiveStatus_Active'),
      );
      expect(
        auditValueText(l10n, 'Payment', 'Status', 'Unknown_Value_X'),
        'Unknown_Value_X',
      );
    });

    test('a login result and its tone; a user agent made short', () {
      final log = LoginLog.fromJson(_login);
      expect(log.result, LoginResult.unknownUser);
      expect(log.result!.isOk, isFalse);
      expect(shortUserAgent(log.userAgent), 'Chrome, Windows');
      expect(LoginResult.parse('Nope'), isNull);
    });

    test('an export log counts its columns', () {
      final log = ExportLog.fromJson(_exportLog);
      expect(log.columnCount, 3);
      expect(log.rowCount, 148);
      expect(log.userRole, Role.manager);
      expect(auditExportLabel(l10n, 'report-pdf-finance'), isNotEmpty);
    });
  });

  group('repository', () {
    final range = (from: DateTime(2026, 10), to: DateTime(2026, 10, 31));

    test('actions go with the period, the filters and the branch', () async {
      final adapter = FakeHttpAdapter.json(_page([_action]));
      final page = await AuditRepository(fakeDio(adapter)).actions(
        pageNumber: 2,
        pageSize: 20,
        range: range,
        action: AuditActionKind.softDeleted,
        entityType: 'Student',
        centerId: 4,
      );
      expect(page.data, hasLength(1));
      final request = adapter.requests.single;
      expect(request.path, '/Audit/actions');
      expect(request.queryParameters, {
        'from': '2026-10-01',
        'to': '2026-10-31',
        'pageNumber': 2,
        'pageSize': 20,
        'centerId': 4,
        'action': 'SoftDeleted',
        'entityType': 'Student',
      });
    });

    test('one action in full by its key', () async {
      final adapter = FakeHttpAdapter.json({'data': _action});
      await AuditRepository(fakeDio(adapter)).action('job:12');
      expect(adapter.requests.single.path, '/Audit/actions/job%3A12');
    });

    test(
      'logins send failedOnly only when asked; exports their type',
      () async {
        final adapter = FakeHttpAdapter.json(_page([]));
        final repository = AuditRepository(fakeDio(adapter));
        await repository.logins(
          pageNumber: 1,
          pageSize: 20,
          range: range,
          failedOnly: true,
        );
        await repository.logins(pageNumber: 1, pageSize: 20, range: range);
        await repository.exportLogs(
          pageNumber: 1,
          pageSize: 20,
          range: range,
          exportType: 'timesheet',
        );
        expect(adapter.requests[0].path, '/Audit/logins');
        expect(adapter.requests[0].queryParameters['failedOnly'], isTrue);
        expect(
          adapter.requests[1].queryParameters,
          isNot(contains('failedOnly')),
        );
        expect(adapter.requests[2].path, '/Export/logs');
        expect(adapter.requests[2].queryParameters['exportType'], 'timesheet');
      },
    );
  });

  group('rights', () {
    test('the journals are the Manager\'s and the SuperAdmin\'s', () {
      for (final path in [
        AppRoutes.audit,
        AppRoutes.exportLogs,
        AppRoutes.loginLog,
      ]) {
        expect(canAccessPath(Role.manager, path), isTrue, reason: path);
        expect(canAccessPath(Role.superAdmin, path), isTrue, reason: path);
        expect(canAccessPath(Role.admin, path), isFalse, reason: path);
        expect(canAccessPath(Role.mentor, path), isFalse, reason: path);
      }
    });
  });

  group('screens', () {
    Future<FakeHttpAdapter> pump(
      WidgetTester tester,
      Widget screen, {
      Object? body,
      int statusCode = 200,
    }) async {
      final adapter = FakeHttpAdapter((options) async {
        if (statusCode != 200) return jsonBody({}, statusCode: statusCode);
        return jsonBody(body);
      });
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
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('the change history shows an action and opens it', (
      tester,
    ) async {
      await pump(tester, const AuditScreen(), body: _page([_action]));
      expect(find.text('История изменений'), findsOneWidget);
      expect(find.textContaining('Суман Хочиева'), findsWidgets);
      expect(find.textContaining('Али Каримов'), findsOneWidget);

      await tester.tap(find.textContaining('Али Каримов'));
      await tester.pumpAndSettle();
      expect(find.text('185.12.34.56'), findsOneWidget);
      expect(find.text(l10n.auditOpenCard), findsOneWidget);
    });

    testWidgets('an empty history says so', (tester) async {
      await pump(tester, const AuditScreen(), body: _page([]));
      expect(find.text(l10n.auditEmpty), findsOneWidget);
    });

    testWidgets('an error of the history offers a retry', (tester) async {
      await pump(tester, const AuditScreen(), statusCode: 500);
      expect(find.text(l10n.retry), findsOneWidget);
    });

    testWidgets('the export log shows what, who and how many rows', (
      tester,
    ) async {
      await pump(tester, const ExportLogsScreen(), body: _page([_exportLog]));
      expect(find.text(l10n.auditExportTitle), findsOneWidget);
      expect(find.textContaining('Али Каримов'), findsOneWidget);
      expect(find.textContaining(l10n.auditExportRows(148)), findsOneWidget);
    });

    testWidgets('the login log shows an unknown login and its result', (
      tester,
    ) async {
      await pump(tester, const LoginLogScreen(), body: _page([_login]));
      expect(find.text(l10n.auditLoginsUnknown), findsOneWidget);
      expect(find.text(LoginResult.unknownUser.label(l10n)), findsOneWidget);
      expect(find.textContaining('Chrome, Windows'), findsOneWidget);
    });
  });
}
