import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/receipt_complaint.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/providers/complaint_actions.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/screens/complaints_screen.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_control_summary_body.dart';
import 'package:nizom_crm_mobile/features/more/domain/more_entry.dart';
import 'package:nizom_crm_mobile/features/more/presentation/more_entries.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

const _student = {
  'id': 4,
  'centerId': 1,
  'centerName': 'Main Office',
  'studentId': 4,
  'studentName': 'Мадина Назарова',
  'accountLogId': 478,
  'receiptCode': 'Rud9CbirighR',
  'operationType': 'TopUp',
  'amount': 750,
  'operationDate': '2026-10-25T13:45:40+00:00',
  'cashierName': 'Каримова Нигина',
  'text': 'Я платил 1000 сомони, а в чеке 750',
  'contactPhone': '+992 900 77 77 77',
  'status': 0,
  'createdAt': '2026-10-25T13:46:11+00:00',
};

const _payout = {
  'id': 5,
  'studentId': null,
  'accountLogId': null,
  'payrollRecordId': 9,
  'studentName': 'Учитель 1',
  'operationType': 'PayrollPayout',
  'amount': 3300,
  'text': 'Мне выдали меньше',
  'status': 1,
  'resolvedByName': 'Управляющий',
  'resolvedAt': '2026-10-26T08:00:00+00:00',
  'resolutionNote': 'Проверили: всё верно',
};

void main() {
  test('a complaint of a student and a complaint of a payout are read', () {
    final student = ReceiptComplaint.fromJson(_student);
    expect(student.isPayout, isFalse);
    expect(student.resolved, isFalse);
    expect(student.studentId, 4);
    expect(student.amount, 750);

    final payout = ReceiptComplaint.fromJson(_payout);
    expect(payout.isPayout, isTrue);
    expect(payout.resolved, isTrue);
    expect(payout.studentId, isNull);
    expect(payout.resolutionNote, 'Проверили: всё верно');
  });

  test('only the manager and the SuperAdmin reach the complaints', () {
    expect(canAccessPath(Role.manager, '/complaints'), isTrue);
    expect(canAccessPath(Role.superAdmin, '/complaints'), isTrue);
    for (final role in [Role.admin, Role.mentor, Role.student, Role.user]) {
      expect(canAccessPath(role, '/complaints'), isFalse, reason: '$role');
    }
    final money = visibleMoreEntries(Role.manager)[MoreSection.money]!;
    expect(money.map((e) => e.path), contains('/complaints'));
    expect(
      visibleMoreEntries(Role.admin)[MoreSection.money]!.map((e) => e.path),
      isNot(contains('/complaints')),
    );
  });

  Future<FakeHttpAdapter> open(
    WidgetTester tester, {
    List<Map<String, dynamic>> data = const [_student],
    Role role = Role.manager,
    int? centerId,
    bool readOnly = false,
  }) async {
    final adapter = FakeHttpAdapter(
      (request) async => request.method == 'POST'
          ? jsonBody({'statusCode': 200})
          : jsonBody({
              'statusCode': 200,
              'pageNumber': 1,
              'pageSize': 12,
              'totalPages': 1,
              'totalRecords': data.length,
              'data': data,
            }),
    );
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      const ComplaintsScreen(),
      scaffold: false,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        currentRoleProvider.overrideWithValue(role),
        isReadOnlyProvider.overrideWithValue(readOnly),
        if (centerId != null)
          centerIdFilterProvider.overrideWithValue(centerId),
      ],
    );
    return adapter;
  }

  testWidgets('the open complaints come first and a row opens the whole text', (
    tester,
  ) async {
    final adapter = await open(tester);

    expect(adapter.requests.single.path, '/ReceiptComplaints');
    expect(adapter.requests.single.queryParameters['status'], 'New');
    expect(find.text('Мадина Назарова'), findsOneWidget);

    await tester.tap(find.text('Мадина Назарова'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.complaintsSectionOperation), findsOneWidget);
    expect(find.text('Каримова Нигина'), findsOneWidget);
    // Not closed: no answer block.
    expect(find.text(_l10n.complaintsSectionResolution), findsNothing);
  });

  testWidgets('the views ask for their own status, "All" sends none', (
    tester,
  ) async {
    final adapter = await open(tester);

    await tester.tap(find.text(_l10n.complaintsStatusResolved));
    await tester.pumpAndSettle();
    expect(adapter.requests.last.queryParameters['status'], 'Resolved');

    await tester.tap(find.text(_l10n.filterAll));
    await tester.pumpAndSettle();
    expect(
      adapter.requests.last.queryParameters.containsKey('status'),
      isFalse,
    );
  });

  testWidgets('a closed payout complaint shows who answered and what', (
    tester,
  ) async {
    await open(tester, data: const [_payout]);

    await tester.tap(find.text('Учитель 1'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.complaintsPaidTo), findsOneWidget);
    expect(find.text(_l10n.complaintsSectionResolution), findsOneWidget);
    expect(find.text('Проверили: всё верно'), findsOneWidget);
  });

  testWidgets('an empty list says so, a SuperAdmin sends the picked branch', (
    tester,
  ) async {
    final adapter = await open(
      tester,
      data: const [],
      role: Role.superAdmin,
      centerId: 5,
    );

    expect(find.text(_l10n.complaintsEmpty), findsOneWidget);
    expect(adapter.requests.single.queryParameters['centerId'], 5);
  });

  testWidgets(
    'a payout with no name keeps one title; the next page is loaded',
    (tester) async {
      final adapter = FakeHttpAdapter(
        (request) async => jsonBody({
          'statusCode': 200,
          'pageNumber': request.queryParameters['pageNumber'],
          'pageSize': 12,
          'totalPages': 2,
          'totalRecords': 13,
          'data': request.queryParameters['pageNumber'] == 2
              ? [
                  {'id': 99, 'text': 'Вторая страница', 'status': 0},
                ]
              : [
                  for (var i = 1; i <= 12; i++)
                    {
                      'id': i,
                      'operationType': 'PayrollPayout',
                      'text': 'Жалоба $i',
                      'status': 0,
                    },
                ],
        }),
      );
      await tester.binding.setSurfaceSize(const Size(400, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        const ComplaintsScreen(),
        scaffold: false,
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          currentRoleProvider.overrideWithValue(Role.manager),
        ],
      );

      // No name and no sum: the title is the operation and nothing repeats it.
      expect(find.text(_l10n.complaintsPayout), findsWidgets);
      expect(find.text('Жалоба 1'), findsOneWidget);

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -6000));
      await tester.pumpAndSettle();
      expect(adapter.requests.last.queryParameters['pageNumber'], 2);
      expect(find.text('Вторая страница'), findsOneWidget);
    },
  );

  testWidgets(
    'an open complaint is closed with a note, an empty note is not sent',
    (tester) async {
      final adapter = await open(tester);
      await tester.tap(find.text('Мадина Назарова'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(AppButton, _l10n.complaintsResolve));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(AppButton, _l10n.complaintsResolveSubmit),
      );
      await tester.pumpAndSettle();
      expect(find.text(_l10n.complaintsResolveMissing), findsOneWidget);
      expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);

      await tester.enterText(
        find.byType(TextField).last,
        'Проверили кассу: всё верно',
      );
      await tester.tap(
        find.widgetWithText(AppButton, _l10n.complaintsResolveSubmit),
      );
      await tester.pumpAndSettle();

      final post = adapter.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/ReceiptComplaints/4/resolve');
      expect(post.data, {'note': 'Проверили кассу: всё верно'});
      // Both sheets are shut and the list was asked for again.
      expect(find.text(_l10n.complaintsResolveTitle), findsNothing);
      expect(adapter.requests.last.method, 'GET');
    },
  );

  testWidgets('a closed complaint has no "Close" button', (tester) async {
    await open(tester, data: const [_payout]);
    await tester.tap(find.text('Учитель 1'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.complaintsResolve), findsNothing);
  });

  testWidgets('with the subscription paused nothing is sent to close', (
    tester,
  ) async {
    final adapter = await open(tester, readOnly: true);
    await tester.tap(find.text('Мадина Назарова'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, _l10n.complaintsResolve));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);
  });

  testWidgets(
    'the cash control offers the complaints only while some are open',
    (tester) async {
      Future<void> show(int open) => pumpApp(
        tester,
        SingleChildScrollView(
          child: CashControlSummaryBody(
            summary: CashControlSummary(
              totals: const CashierTotals(),
              openComplaints: open,
            ),
            onOpenTab: (_) {},
            onOpenWithoutReceipt: (_) {},
          ),
        ),
      );

      await show(2);
      expect(find.text(_l10n.cashOpenComplaints), findsOneWidget);
      await show(0);
      expect(find.text(_l10n.cashOpenComplaints), findsNothing);
    },
  );

  test(
    'closing a complaint reloads the cash control\'s count of open ones',
    () async {
      final adapter = FakeHttpAdapter(
        (request) async => jsonBody({
          'statusCode': 200,
          'data': {'totals': <String, dynamic>{}, 'openComplaints': 1},
        }),
      );
      final container = ProviderContainer(
        overrides: [dioProvider.overrideWithValue(fakeDio(adapter))],
      );
      addTearDown(container.dispose);
      final sub = container.listen(cashControlSummaryProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(cashControlSummaryProvider.future);
      int summaryAsked() =>
          adapter.requests.where((r) => r.path.contains('CashControl')).length;
      expect(summaryAsked(), 1);

      await container.read(complaintActionsProvider).resolve(4, 'Проверили');
      await container.read(cashControlSummaryProvider.future);

      expect(
        adapter.requests.any((r) => r.path.endsWith('/4/resolve')),
        isTrue,
      );
      expect(summaryAsked(), 2);
    },
  );
}
