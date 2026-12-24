import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';

import '../../../support/fake_http_adapter.dart';
import '../../../support/routed_app.dart';
import '../reports_fixtures.dart';

/// The server of the report screens: every address answers with its fixture, a file with one byte.
/// [refuse] says which request is refused and with what words.
FakeHttpAdapter reportsServer({String? Function(RequestOptions)? refuse}) =>
    FakeHttpAdapter((options) async {
      final reason = refuse?.call(options);
      if (reason != null) {
        return jsonBody({
          'statusCode': 400,
          'message': reason,
        }, statusCode: 400);
      }
      final path = options.path;
      if (options.responseType == ResponseType.bytes) {
        return ResponseBody.fromBytes(Uint8List.fromList([1]), 200);
      }
      if (path == '/Reports/catalog') return jsonBody(catalogBody);
      if (path.endsWith('/run')) return jsonBody(runBody);
      if (path == '/Reports/analytics') return jsonBody(analyticsBody);
      if (path == '/Reports/attention') return jsonBody(attentionBody);
      if (path.startsWith('/Reports/templates')) return jsonBody(templatesBody);
      if (path.startsWith('/Reports/options/')) {
        return jsonBody({'statusCode': 200, 'data': <Object>[]});
      }
      return jsonBody({'statusCode': 404}, statusCode: 404);
    });

/// Pumps [screen] on a tall phone; gives the requests it made and the screens it opened.
Future<({FakeHttpAdapter server, List<OpenedRoute> opened})> pumpReports(
  WidgetTester tester,
  Widget screen, {
  Role role = Role.manager,
  bool readOnly = false,
  FakeHttpAdapter? server,
}) async {
  final adapter = server ?? reportsServer();
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final opened = await pumpRoutedApp(
    tester,
    screen,
    scaffold: false,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(readOnly),
      currentRoleProvider.overrideWithValue(role),
      centerIdFilterProvider.overrideWithValue(null),
    ],
  );
  return (server: adapter, opened: opened);
}

/// The names of the files handed to the system "Share" sheet, in order. The files are really
/// written, so wait for them with [pumpUntilShared].
List<String> recordSharedFiles(WidgetTester tester) {
  final shared = <String>[];
  final folder = Directory.systemTemp.createTempSync('nizom_share');
  final messenger = tester.binding.defaultBinaryMessenger;
  const share = MethodChannel('dev.fluttercommunity.plus/share');
  const paths = MethodChannel('plugins.flutter.io/path_provider');
  messenger
    ..setMockMethodCallHandler(paths, (_) async => folder.path)
    ..setMockMethodCallHandler(share, (call) async {
      final files = (call.arguments as Map)['paths'] as List?;
      shared.addAll([
        for (final path in files ?? const []) '$path'.split('/').last,
      ]);
      return 'ok';
    });
  addTearDown(() {
    messenger
      ..setMockMethodCallHandler(paths, null)
      ..setMockMethodCallHandler(share, null);
    folder.deleteSync(recursive: true);
  });
  return shared;
}

/// Lets the file be written and handed over: disk work does not run on the test's fake clock.
Future<void> pumpUntilShared(WidgetTester tester, List<String> shared) async {
  for (var i = 0; i < 50 && shared.isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

/// Taps a key of the row over a report: the row scrolls sideways, so the key may be out of sight.
Future<void> tapControl(WidgetTester tester, String label) async {
  final chip = find.widgetWithText(FilterChipKey, label);
  await tester.ensureVisible(chip);
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

/// The body of the last request for the rows.
Map<String, Object?> lastRun(FakeHttpAdapter server) =>
    server.requests.lastWhere((r) => r.path.endsWith('/run')).data
        as Map<String, Object?>;
