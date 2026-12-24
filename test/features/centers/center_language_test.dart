import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/widgets/center_language_tile.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

void main() {
  /// The branch's card and its language, which a `PATCH` changes ([refuse] — answers 400).
  Future<({FakeHttpAdapter server, List<bool> changes})> pump(
    WidgetTester tester, {
    int? branch = 3,
    bool readOnly = false,
    bool refuse = false,
  }) async {
    var language = 'tg';
    final server = FakeHttpAdapter((options) async {
      if (options.method == 'PATCH') {
        if (refuse) {
          return jsonBody({
            'message': 'Язык не поддерживается',
          }, statusCode: 400);
        }
        language = (options.data as Map<String, dynamic>)['language'] as String;
        return jsonBody({'data': 'ok'});
      }
      return jsonBody({
        'data': {'id': 3, 'name': 'Nizom', 'language': language},
      });
    });
    final changes = <bool>[];
    await pumpApp(
      tester,
      CenterLanguageTile(onChanged: () => changes.add(true)),
      overrides: [
        dioProvider.overrideWithValue(fakeDio(server)),
        isReadOnlyProvider.overrideWithValue(readOnly),
        effectiveCenterIdProvider.overrideWithValue(branch),
      ],
    );
    await tester.pumpAndSettle();
    return (server: server, changes: changes);
  }

  Iterable<Object?> patches(FakeHttpAdapter server) => server.requests
      .where((request) => request.method == 'PATCH')
      .map((request) => request.path);

  testWidgets('the branch language is picked and saved at once', (
    tester,
  ) async {
    final (:server, :changes) = await pump(tester);
    expect(server.requests.single.path, '/Center/by-id');
    expect(server.requests.single.queryParameters, {'id': 3});
    expect(find.text('Тоҷикӣ'), findsOneWidget);

    await tester.tap(find.text('Язык филиала'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();

    final patch = server.requests.firstWhere((r) => r.method == 'PATCH');
    expect(patch.path, '/Center/3/language');
    expect(patch.data, {'language': 'ru'});
    expect(changes, hasLength(1));
    expect(find.text('Русский'), findsOneWidget);
    expect(find.text('Язык филиала изменён'), findsOneWidget);
  });

  testWidgets('the same language is not sent again', (tester) async {
    final (:server, :changes) = await pump(tester);
    await tester.tap(find.text('Язык филиала'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тоҷикӣ').last);
    await tester.pumpAndSettle();
    expect(patches(server), isEmpty);
    expect(changes, isEmpty);
  });

  testWidgets('a refusal says why and the old language stays', (tester) async {
    final (:server, :changes) = await pump(tester, refuse: true);
    await tester.tap(find.text('Язык филиала'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(patches(server), hasLength(1));
    expect(changes, isEmpty);
    expect(find.text('Язык не поддерживается'), findsOneWidget);
    expect(find.text('Тоҷикӣ'), findsOneWidget);
  });

  testWidgets('a paused subscription only reads it', (tester) async {
    await pump(tester, readOnly: true);
    await tester.tap(find.text('Язык филиала'));
    await tester.pumpAndSettle();
    expect(find.text('Русский'), findsNothing);
  });

  testWidgets('no branch, no tile and no request', (tester) async {
    final (:server, changes: _) = await pump(tester, branch: null);
    expect(server.requests, isEmpty);
    expect(find.text('Язык филиала'), findsNothing);
  });
}
