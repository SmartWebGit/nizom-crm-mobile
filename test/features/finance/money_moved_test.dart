import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_issues_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_actions.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/money_moved.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_http_adapter.dart';

/// A container whose server answers every list with [pages] pages of [rows].
Future<(ProviderContainer, FakeHttpAdapter)> _container({
  List<Map<String, Object?>> rows = const [],
  int pages = 1,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final adapter = FakeHttpAdapter(
    (request) async => jsonBody({
      'pageNumber': 1,
      'pageSize': 200,
      'totalPages': pages,
      'totalRecords': rows.length * pages,
      'data': rows,
    }),
  );
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      dioProvider.overrideWithValue(fakeDio(adapter)),
    ],
  );
  addTearDown(container.dispose);
  return (container, adapter);
}

/// How many times [path] was read.
int _reads(FakeHttpAdapter adapter, String path) =>
    adapter.requests.where((r) => r.path == path && r.method == 'GET').length;

void main() {
  const attending = '/CashControl/attending-not-paying';

  test('a payment: who attends without paying is read again', () async {
    final (container, adapter) = await _container();
    container.listen(cashAttendingProvider, (_, _) {});
    await container.read(cashAttendingProvider.future);
    expect(_reads(adapter, attending), 1);

    final reload = Provider<void Function()>(
      (ref) =>
          () => reloadCashReports(ref),
    );
    container.read(reload)();
    await container.read(cashAttendingProvider.future);
    expect(_reads(adapter, attending), 2);
  });

  test('a write-off: the cash control, the till of the day and the sum of the '
      'period are read again', () async {
    final (container, adapter) = await _container();
    final writtenOff = periodWriteOffsProvider(FinancePeriod.thisMonth);
    final till = dailyCashProvider(CashFlowType.income);
    container
      ..listen(cashAttendingProvider, (_, _) {})
      ..listen(cashControlSummaryProvider, (_, _) {}, onError: (_, _) {})
      ..listen(writtenOff, (_, _) {})
      ..listen(till, (_, _) {}, onError: (_, _) {});
    await container.read(cashAttendingProvider.future);
    await container.read(writtenOff.future);
    await pumpEventQueue();
    final before = {
      for (final path in adapter.requests.map((r) => r.path).toSet())
        path: _reads(adapter, path),
    };
    expect(before.keys, containsAll([attending, '/DebtWriteOffs']));
    expect(before, hasLength(4));

    await container
        .read(financeActionsProvider)
        .writeOff(
          studentId: 52,
          charge: (cycleId: 1, clusterCycleId: null),
          reason: 'Болел весь месяц',
        );
    await pumpEventQueue();
    for (final MapEntry(key: path, value: reads) in before.entries) {
      expect(_reads(adapter, path), reads + 1, reason: path);
    }
  });

  group('what was forgiven in a period', () {
    final period = FinancePeriod.custom(
      from: DateTime(2026, 11),
      to: DateTime(2026, 11, 30),
    );
    const rows = [
      {'id': 1, 'amount': 300},
      {'id': 2, 'amount': 69},
    ];

    test('one page: the count and the sum', () async {
      final (container, _) = await _container(rows: rows);
      final written = periodWriteOffsProvider(period);
      container.listen(written, (_, _) {});
      expect(await container.read(written.future), (count: 2, amount: 369));
    });

    test('more than a page: only the count, never the sum of a part', () async {
      final (container, _) = await _container(rows: rows, pages: 2);
      final written = periodWriteOffsProvider(period);
      container.listen(written, (_, _) {});
      expect(await container.read(written.future), (count: 4, amount: null));
    });
  });
}
