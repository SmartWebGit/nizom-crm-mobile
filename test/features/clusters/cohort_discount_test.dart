import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_discount_form.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_discount_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

const _student = CohortStudent(studentId: 501, studentName: 'Фотима Каримова');

/// Opens the sheet with the server answering [answer] to every request.
Future<FakeHttpAdapter> _open(
  WidgetTester tester, {
  required Object? Function(RequestOptions request) answer,
  bool readOnly = false,
}) async {
  final adapter = FakeHttpAdapter((request) async {
    final body = answer(request);
    return body is ResponseBody ? body : jsonBody(body);
  });
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    Consumer(
      builder: (context, ref, _) => TextButton(
        onPressed: () =>
            CohortDiscountSheet.show(context, cohortId: 7, student: _student),
        child: const Text('open'),
      ),
    ),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(readOnly),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return adapter;
}

Future<void> _press(WidgetTester tester, String label) async {
  final button = find.widgetWithText(AppButton, label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Map<String, dynamic> _found(List<Map<String, dynamic>> rows) => {
  'statusCode': 200,
  'data': rows,
};

void main() {
  testWidgets('it asks the server for the discount in force and starts from '
      'its amount; the discount can be taken off', (tester) async {
    final adapter = await _open(
      tester,
      answer: (request) => request.method == 'GET'
          ? _found([
              {'id': 15, 'discountAmount': 200},
            ])
          : {'statusCode': 200},
    );

    expect(adapter.requests.first.path, '/Discounts/cluster');
    expect(adapter.requests.first.queryParameters, {
      'studentId': 501,
      'clusterGroupId': 7,
    });
    expect(find.text('200'), findsOneWidget);
    expect(find.text(_l10n.cohortDiscountNote), findsOneWidget);

    await _press(tester, _l10n.groupDiscountRemove);
    expect(adapter.requests.last.method, 'DELETE');
    expect(adapter.requests.last.path, '/Discounts/cluster/15');
  });

  testWidgets('a student without a discount gets an empty field, no "Remove", '
      'and the amount goes to the cluster route', (tester) async {
    final adapter = await _open(
      tester,
      answer: (request) =>
          request.method == 'GET' ? _found([]) : {'statusCode': 201},
    );

    expect(
      find.widgetWithText(AppButton, _l10n.groupDiscountRemove),
      findsNothing,
    );
    await tester.enterText(find.byType(TextFormField), '150,5');
    await _press(tester, _l10n.studentSaveSubmit);

    expect(adapter.requests.last.method, 'POST');
    expect(adapter.requests.last.path, '/Discounts/cluster');
    expect(adapter.requests.last.data, {
      'studentId': 501,
      'clusterGroupId': 7,
      'discountAmount': 150.5,
    });
  });

  testWidgets('a wrong amount is not sent', (tester) async {
    final adapter = await _open(tester, answer: (_) => _found([]));

    await _press(tester, _l10n.studentSaveSubmit);

    expect(find.text(_l10n.groupDiscountInvalid), findsOneWidget);
    expect(adapter.requests.where((r) => r.method != 'GET'), isEmpty);
  });

  testWidgets('a rejected save keeps the sheet open and shows the error', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      answer: (request) => request.method == 'GET'
          ? _found([])
          : jsonBody({'statusCode': 404}, statusCode: 404),
    );

    await tester.enterText(find.byType(TextFormField), '100');
    await _press(tester, _l10n.studentSaveSubmit);

    expect(adapter.requests.last.method, 'POST');
    expect(find.byType(AppErrorPlate), findsOneWidget);
    expect(find.byType(CohortDiscountForm), findsOneWidget);
  });

  testWidgets('with the subscription paused nothing is sent', (tester) async {
    final adapter = await _open(
      tester,
      readOnly: true,
      answer: (request) => request.method == 'GET'
          ? _found([
              {'id': 15, 'discountAmount': 200},
            ])
          : {'statusCode': 200},
    );

    await tester.enterText(find.byType(TextFormField), '100');
    await _press(tester, _l10n.studentSaveSubmit);
    await _press(tester, _l10n.groupDiscountRemove);

    expect(adapter.requests.where((r) => r.method != 'GET'), isEmpty);
  });
}
