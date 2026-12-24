import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/top_up_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

void main() {
  Future<FakeHttpAdapter> pumpSheet(
    WidgetTester tester,
    List<ResponseBodyAnswer> answers,
  ) async {
    var call = 0;
    final adapter = FakeHttpAdapter(
      (_) async =>
          answers[call < answers.length ? call++ : answers.length - 1](),
    );
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => TopUpSheet.show(
            context,
            studentId: 52,
            studentName: 'Фаридун Эшонов',
            accountCode: '674894',
            totalDue: 300,
          ),
          child: const Text('open'),
        ),
      ),
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
      ],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return adapter;
  }

  testWidgets('the due sum goes in by a tap, the button says it and sends it '
      'with a key', (tester) async {
    final adapter = await pumpSheet(tester, [
      () => jsonBody({
        'statusCode': 200,
        'data': {'accountCode': '674894', 'balance': 450, 'isActive': true},
      }),
    ]);

    await tester.tap(find.text('Вся сумма к оплате · ${formatTjs(300)}'));
    await tester.pumpAndSettle();
    final played = recordSounds();
    await tester.tap(find.text('Принять ${formatTjs(300)} · Наличными'));
    await tester.pumpAndSettle();

    final request = adapter.requests.single;
    expect(request.path, '/StudentAccounts/topup');
    expect(request.data, {
      'accountCode': '674894',
      'amount': 300,
      'method': 'cash',
    });
    expect(request.headers[idempotencyHeader], isNotEmpty);
    expect(
      find.text(
        'Оплата ${formatTjs(300)} принята. На кошельке ${formatTjs(450)}',
      ),
      findsOneWidget,
    );
    expect(find.byType(TopUpSheet), findsNothing);
    expect(played, [AppSound.moneyIn]);
  });

  testWidgets('a refused sum stays in the sheet; the second press keeps the '
      'key', (tester) async {
    final adapter = await pumpSheet(tester, [
      () => jsonBody({
        'statusCode': 400,
        'message': 'Сумма одного пополнения — не больше 50000 сомони',
        'code': 'TOPUP_AMOUNT_TOO_LARGE',
      }, statusCode: 400),
      () => jsonBody({
        'statusCode': 200,
        'data': {'accountCode': '674894', 'balance': 150, 'isActive': true},
      }),
    ]);

    await tester.enterText(find.byType(TextFormField).first, '150');
    await tester.tap(find.text('Картой'));
    await tester.pumpAndSettle();
    final played = recordSounds();
    await tester.tap(find.text('Принять ${formatTjs(150)} · Картой'));
    await tester.pumpAndSettle();
    expect(played, [AppSound.error]);

    expect(
      find.text('Сумма одного пополнения — не больше 50000 сомони'),
      findsOneWidget,
    );
    expect(find.byType(TopUpSheet), findsOneWidget);

    await tester.tap(find.text('Принять ${formatTjs(150)} · Картой'));
    await tester.pumpAndSettle();

    expect(adapter.requests, hasLength(2));
    expect(
      adapter.requests.last.headers[idempotencyHeader],
      adapter.requests.first.headers[idempotencyHeader],
    );
    expect((adapter.requests.last.data as Map)['method'], 'card');
    expect(find.byType(TopUpSheet), findsNothing);
  });

  testWidgets('a changed form is another payment: it gets a new key', (
    tester,
  ) async {
    final adapter = await pumpSheet(tester, [
      () => jsonBody({
        'statusCode': 400,
        'message': 'Кошелёк закрыт',
      }, statusCode: 400),
      () => jsonBody({'statusCode': 200}),
    ]);

    await tester.enterText(find.byType(TextFormField).first, '150');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Принять ${formatTjs(150)} · Наличными'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '200');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Принять ${formatTjs(200)} · Наличными'));
    await tester.pumpAndSettle();

    expect(adapter.requests, hasLength(2));
    expect(
      adapter.requests.last.headers[idempotencyHeader],
      isNot(adapter.requests.first.headers[idempotencyHeader]),
    );
  });

  testWidgets('nothing closes the sheet while the money is on its way', (
    tester,
  ) async {
    final answer = Completer<ResponseBody>();
    final adapter = FakeHttpAdapter((_) => answer.future);
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => TopUpSheet.show(
            context,
            studentId: 52,
            studentName: 'Фаридун Эшонов',
            accountCode: '674894',
          ),
          child: const Text('open'),
        ),
      ),
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
      ],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '150');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Принять ${formatTjs(150)} · Наличными'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Back, a tap outside and a drag down: a form opened anew would take the money twice.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    await tester.tapAt(const Offset(200, 20));
    await tester.pump(const Duration(seconds: 1));
    await tester.drag(find.byType(TopUpSheet), const Offset(0, 600));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TopUpSheet), findsOneWidget);
    expect(adapter.requests, hasLength(1));

    answer.complete(jsonBody({'statusCode': 200}));
    await tester.pumpAndSettle();
    expect(find.byType(TopUpSheet), findsNothing);
  });

  testWidgets('a sum the server would refuse is caught under the field', (
    tester,
  ) async {
    final adapter = await pumpSheet(tester, [
      () => jsonBody({'statusCode': 200}),
    ]);

    await tester.enterText(find.byType(TextFormField).first, '60000');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Принять оплату'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Не больше ${formatTjs(50000)} за раз. Большую сумму примите в '
        'несколько приёмов',
      ),
      findsOneWidget,
    );
    expect(adapter.requests, isEmpty);
  });
}

typedef ResponseBodyAnswer = ResponseBody Function();
