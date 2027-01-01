import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/students/presentation/accept_payment.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/top_up_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

const _found = {
  'statusCode': 200,
  'pageNumber': 1,
  'pageSize': 20,
  'totalPages': 1,
  'totalRecords': 1,
  'data': [
    {
      'id': 52,
      'fullName': 'Фаридун Эшонов',
      'phone': '992900101039',
      'walletBalance': 150,
      'groups': [
        {'id': 41, 'name': 'English A1'},
      ],
    },
  ],
};

/// The picker behind a button; [wallet] is what the server says of the found student's wallet.
Future<FakeHttpAdapter> _open(
  WidgetTester tester, {
  Map<String, Object?>? wallet = const {
    'accountCode': '674894',
    'balance': 150,
    'isActive': true,
  },
  Map<String, Object?> found = _found,
}) async {
  final adapter = FakeHttpAdapter((options) async {
    return switch (options.path) {
      '/Student/filter' => jsonBody(found),
      '/StudentAccounts/student/52' =>
        wallet == null
            ? jsonBody({'statusCode': 404}, statusCode: 404)
            : jsonBody({'statusCode': 200, 'data': wallet}),
      '/Student/52/payment-summary' => jsonBody({
        'statusCode': 200,
        'data': {'totalDue': 300, 'walletBalance': 150},
      }),
      _ => jsonBody({'statusCode': 200, 'data': null}),
    };
  });
  await tester.binding.setSurfaceSize(const Size(400, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () => acceptPayment(context),
        child: const Text('open'),
      ),
    ),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      centerIdFilterProvider.overrideWithValue(null),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return adapter;
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(EditableText), text);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first whose money it is, then the sum, ready with the debt', (
    tester,
  ) async {
    final adapter = await _open(tester);
    expect(find.text(_l10n.paymentPickWho), findsOneWidget);
    expect(find.text(_l10n.paymentPickHint), findsOneWidget);

    // One letter would find half of the branch: nothing is asked yet.
    await _type(tester, 'Ф');
    expect(adapter.requests, isEmpty);

    await _type(tester, 'Фари');
    expect(adapter.requests.single.queryParameters['search'], 'Фари');
    expect(
      find.text('${formatPhone('992900101039')} · English A1'),
      findsOneWidget,
    );
    expect(find.text(formatTjs(150)), findsOneWidget);

    await tester.tap(find.text('Фаридун Эшонов'));
    await tester.pumpAndSettle();

    final form = tester.widget<TopUpSheet>(find.byType(TopUpSheet));
    expect(form.accountCode, '674894');
    expect(form.totalDue, 300);
    expect(form.walletBalance, 150);
    expect(find.text(_l10n.topUpFillShortfall(formatTjs(150))), findsOneWidget);
  });

  testWidgets('a phone pasted with signs is asked for as digits', (
    tester,
  ) async {
    final adapter = await _open(tester);

    await _type(tester, '+992 90 010-10-39');

    expect(adapter.requests.single.queryParameters['search'], '992900101039');
  });

  testWidgets('more people fit than are shown: the list says so', (
    tester,
  ) async {
    await _open(tester, found: {..._found, 'totalRecords': 27});

    await _type(tester, 'Фари');

    expect(find.text(_l10n.searchMore(1, 27)), findsOneWidget);
  });

  testWidgets('nobody found says so', (tester) async {
    await _open(
      tester,
      found: {..._found, 'totalRecords': 0, 'data': <Object>[]},
    );

    await _type(tester, 'Абв');

    expect(find.text(_l10n.paymentPickNobody), findsOneWidget);
  });

  testWidgets('a student without an active wallet: no form, a plate says why', (
    tester,
  ) async {
    await _open(
      tester,
      wallet: {'accountCode': '674894', 'balance': 0, 'isActive': false},
    );
    await _type(tester, 'Фари');
    await tester.tap(find.text('Фаридун Эшонов'));
    await tester.pumpAndSettle();

    expect(find.byType(TopUpSheet), findsNothing);
    expect(find.text(_l10n.topUpNoWallet), findsOneWidget);
  });
}
