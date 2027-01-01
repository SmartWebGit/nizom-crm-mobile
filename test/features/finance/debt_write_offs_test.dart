import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/debt_write_offs_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/student_debt_write_offs_block.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/write_off_details_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_picked_chip.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/routed_app.dart';

final _l10n = AppLocalizationsRu();

/// A month forgiven in a course group and one in a cluster group (`debt-write-offs.md`).
const _course = {
  'id': 7,
  'studentId': 52,
  'studentName': 'Фаридун Эшонов',
  'groupId': 46,
  'clusterGroupId': null,
  'groupName': 'English A1',
  'month': 11,
  'year': 2026,
  'amount': 69,
  'exactAmount': 69.23,
  'reason': 'Ученик болел весь месяц',
  'writtenOffAt': '2026-12-10T05:00:00Z',
  'performedByName': 'Мадина Саидова',
};
const _cohort = {
  'id': 8,
  'studentId': 53,
  'studentName': 'Зарина Каримова',
  'groupId': null,
  'clusterGroupId': 9,
  'groupName': 'Кластер 5',
  'month': 10,
  'year': 2026,
  'amount': 300,
  'reason': 'Решение директора',
  'writtenOffAt': '2026-12-09T05:00:00Z',
};

Future<(FakeHttpAdapter, List<OpenedRoute>)> _pump(
  WidgetTester tester,
  Widget child, {
  bool scaffold = false,
}) async {
  final adapter = FakeHttpAdapter((request) async {
    final data = switch (request.path) {
      '/DebtWriteOffs' => [_course, _cohort],
      '/Group/paginated' => [
        {'id': 46, 'name': 'English A1'},
        {'id': 47, 'name': 'English B2'},
      ],
      '/ClusterGroup/simple' => [
        {'id': 46, 'name': 'Кластер 1'},
      ],
      _ => <Object>[],
    };
    return jsonBody({
      'pageNumber': 1,
      'pageSize': 200,
      'totalPages': 1,
      'totalRecords': data.length,
      'data': data,
    });
  });
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final opened = await pumpRoutedApp(
    tester,
    child,
    scaffold: scaffold,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      currentRoleProvider.overrideWithValue(Role.manager),
    ],
  );
  return (adapter, opened);
}

/// What the journal was asked for, the last time.
Map<String, dynamic> _asked(FakeHttpAdapter adapter) => adapter.requests
    .lastWhere((r) => r.path == '/DebtWriteOffs')
    .queryParameters;

void main() {
  testWidgets('a row tells the whole write-off and leads to the student and '
      'the group', (tester) async {
    final (_, opened) = await _pump(tester, const DebtWriteOffsScreen());

    await tester.tap(find.text('Фаридун Эшонов'));
    await tester.pumpAndSettle();
    final sheet = find.byType(WriteOffDetailsSheet);
    Finder inSheet(String text) =>
        find.descendant(of: sheet, matching: find.text(text));
    expect(inSheet(_l10n.writeOffDetailsTitle), findsOneWidget);
    expect(inSheet(formatTjs(69)), findsOneWidget, reason: 'without a sign');
    expect(
      inSheet(_l10n.walletForMonth(formatMonthYear(_l10n, 11, 2026))),
      findsOneWidget,
    );
    expect(inSheet('Ученик болел весь месяц'), findsOneWidget);
    expect(inSheet(_l10n.writeOffBy('Мадина Саидова')), findsOneWidget);
    expect(inSheet(_l10n.moneyExactAmount(formatTjs(69.23))), findsOneWidget);

    await tester.tap(inSheet('English A1'));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(opened.single.location, '${AppRoutes.groups}/46');
  });

  testWidgets('"Only this student" narrows the journal; the cross on the chip '
      'takes it off', (tester) async {
    final (adapter, _) = await _pump(tester, const DebtWriteOffsScreen());
    expect(_asked(adapter).containsKey('studentId'), isFalse);

    await tester.tap(find.text('Фаридун Эшонов'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.writeOffsOnlyStudent));
    await tester.pumpAndSettle();

    expect(_asked(adapter)['studentId'], 52);
    final chip = find.byType(FilterPickedChip);
    expect(
      find.descendant(of: chip, matching: find.text('Фаридун Э.')),
      findsOneWidget,
      reason: 'a long full name would push the cross off the screen',
    );

    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(chip, findsNothing);
    expect(_asked(adapter).containsKey('studentId'), isFalse);
  });

  testWidgets('"Only this group" of a cluster group asks by its own id, and '
      'the chip names a group the list does not have', (tester) async {
    final (adapter, _) = await _pump(tester, const DebtWriteOffsScreen());

    await tester.tap(find.text('Зарина Каримова'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.moneyLinkCohort), findsOneWidget);
    await tester.tap(find.text(_l10n.writeOffsOnlyGroup));
    await tester.pumpAndSettle();

    expect(_asked(adapter)['clusterGroupId'], 9);
    expect(_asked(adapter).containsKey('groupId'), isFalse);
    expect(find.text('Кластер 5'), findsOneWidget);
    expect(find.text(_l10n.moneyLinkCohort), findsNothing);

    // A course group and a cluster group may have the same number and even the same name.
    final clusterChip = find.text('Кластер 5');
    await tester.ensureVisible(clusterChip);
    await tester.pumpAndSettle();
    await tester.tap(clusterChip);
    await tester.pumpAndSettle();
    expect(
      find.text(_l10n.moneyLinkCohort),
      findsNWidgets(2),
      reason: 'the list tells the cluster groups from the course ones',
    );
    await tester.tap(find.text('Кластер 1'));
    await tester.pumpAndSettle();
    expect(_asked(adapter)['clusterGroupId'], 46);

    final reset = find.text(_l10n.filterReset);
    await tester.ensureVisible(reset);
    await tester.pumpAndSettle();
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(_asked(adapter).containsKey('clusterGroupId'), isFalse);
  });

  testWidgets('opened for the days of a money screen, it asks for them at '
      'once', (tester) async {
    final (adapter, _) = await _pump(
      tester,
      DebtWriteOffsScreen(
        initialPeriod: FinancePeriod.custom(
          from: DateTime(2026, 11),
          to: DateTime(2026, 11, 30),
        ),
      ),
    );
    final asked = [
      for (final request in adapter.requests)
        if (request.path == '/DebtWriteOffs') request.queryParameters,
    ];
    expect(asked, hasLength(1), reason: 'never the whole journal first');
    expect(asked.single['from'], '2026-11-01');
    expect(asked.single['to'], '2026-11-30');
  });

  testWidgets("on the student's card the sheet has no way back to them", (
    tester,
  ) async {
    await _pump(
      tester,
      const SingleChildScrollView(
        child: StudentDebtWriteOffsBlock(studentId: 52),
      ),
      scaffold: true,
    );

    await tester.tap(find.textContaining('English A1'));
    await tester.pumpAndSettle();
    expect(find.byType(WriteOffDetailsSheet), findsOneWidget);
    expect(find.text(_l10n.cashOpenStudent), findsNothing);
    expect(find.text(_l10n.writeOffsOnlyStudent), findsNothing);
    expect(find.text(_l10n.writeOffsOnlyGroup), findsNothing);
    expect(find.text(_l10n.filterGroup), findsOneWidget, reason: 'the link');
  });
}
