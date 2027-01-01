import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_screen.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_columns.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_related_location.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_tab.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_movement_row.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_chart.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

Map<String, Object?> _counters({
  int sent = 0,
  int failed = 0,
  int blocked = 0,
}) => {
  'total': sent + failed + blocked,
  'sent': sent,
  'delivered': sent,
  'failed': failed,
  'blocked': blocked,
  'chargedParts': sent * 2,
};

final _summary = {
  'totals': _counters(sent: 30, failed: 3, blocked: 5),
  'byEvent': [
    {'eventType': 5, 'eventName': 'WalletTopUp', ..._counters(sent: 20)},
    {'eventType': 99, 'eventName': 'Brand new', ..._counters(sent: 10)},
  ],
  'bySource': [
    {'source': 0, ..._counters(sent: 30, failed: 3)},
  ],
  'byDay': [
    {'date': '2026-12-10T00:00:00', ..._counters(sent: 10)},
    {'date': '2026-12-11T00:00:00', ..._counters()},
    {'date': '2026-12-12T00:00:00', ..._counters(sent: 20, failed: 3)},
  ],
  'balance': {
    'balance': 40,
    'lowThreshold': 50,
    'isLow': true,
    'averageDailyUsage': 2.7,
    'estimatedDaysLeft': 14,
  },
};

final _movement = {
  'id': 1,
  'delta': -2,
  'type': 1,
  'comment': 'SMS ученику',
  'performedByUserName': null,
  'smsLogId': 7,
  'createdAt': '2026-12-12T05:00:00Z',
};

final _grant = {
  'id': 2,
  'delta': 500,
  'type': 0,
  'comment': 'Оплата за декабрь',
  'performedByUserName': 'NIZOM',
  'createdAt': '2026-12-01T05:00:00Z',
};

final _details = {
  'id': 7,
  'status': 0,
  'text': 'Салом! Пардохт қабул шуд.',
  'phoneNumber': '992900101044',
  'eventType': 5,
  'source': 0,
  'recipientName': 'Ахмад Шоев',
  'studentId': 39,
  'parts': 2,
  'charCount': 96,
  'chargedParts': 2,
  'relatedEntityType': 0,
  'relatedEntityId': 12,
  'relatedEntityName': 'English A1',
  'resendOfLogId': 5,
  'timeline': [
    {'at': '2026-12-12T05:00:00Z', 'title': 'Создано'},
    {'at': '2026-12-12T05:01:00Z', 'title': 'Принято провайдером'},
  ],
  'balanceMovements': [_movement],
  'createdAt': '2026-12-12T05:00:00Z',
};

Map<String, Object?> _page(List<Map<String, Object?>> rows) => {
  'pageNumber': 1,
  'pageSize': 12,
  'totalPages': 1,
  'totalRecords': rows.length,
  'data': rows,
};

SmsSummary _read(Map<String, Object?> json) =>
    SmsSummary.fromJson(json.cast<String, dynamic>());

void main() {
  group('domain', () {
    test('the summary reads the events, the sources and the days', () {
      final summary = _read(_summary);
      expect(summary.byEvent.first.event, SmsEventType.walletTopUp);
      // An event the app does not know yet is still counted.
      expect(summary.byEvent.last.event, isNull);
      expect(summary.bySource.single.source, SmsSource.auto);
      expect(summary.byDay.map((row) => row.day), [
        DateTime(2026, 12, 10),
        DateTime(2026, 12, 11),
        DateTime(2026, 12, 12),
      ]);
      expect(summary.balance?.averageDailyUsage, 2.7);
    });

    test('blocked SMS are an alarm only while the balance is empty', () {
      bool out(Object? balance) =>
          _read({..._summary, 'balance': balance}).isBalanceOut;
      expect(out({'balance': 0, 'lowThreshold': 50, 'isLow': true}), isTrue);
      expect(out({'balance': 40, 'lowThreshold': 50}), isFalse);
      // Every branch at once: which balance is empty is not known.
      expect(out(null), isTrue);
      expect(
        _read({'totals': _counters(sent: 1), 'balance': null}).isBalanceOut,
        isFalse,
      );
    });

    test('a long period is drawn by month', () {
      List<SmsDayCounters> days(int count) => [
        for (var i = 0; i < count; i++)
          (
            day: DateTime(2026, 10, 1 + i),
            counters: const SmsCounters(total: 2, sent: 2),
          ),
      ];
      expect(smsColumns(_l10n, days(31)), hasLength(31));
      expect(smsColumns(_l10n, days(31)).first.mark, '1\u00A0окт');
      final months = smsColumns(_l10n, days(92));
      expect(months.map((column) => column.mark), ['Окт', 'Нояб', 'Дек']);
      expect(months.first.values.first, 62);
    });

    test('what the SMS is about opens only a screen the role has', () {
      SmsLog log(int type) =>
          SmsLog.fromJson({..._details, 'relatedEntityType': type});
      expect(smsRelatedLocation(log(0), Role.admin), '/groups/12');
      expect(smsRelatedLocation(log(1), Role.admin), '/cohorts/12');
      expect(smsRelatedLocation(log(2), Role.admin), '/tasks/12');
      // A payment has no screen; the salary record is not the cashier's.
      expect(smsRelatedLocation(log(4), Role.admin), isNull);
      expect(smsRelatedLocation(log(5), Role.admin), isNull);
      expect(
        smsRelatedLocation(log(5), Role.manager),
        '/finance/salary/records/12',
      );
    });
  });

  group('screens', () {
    Future<FakeHttpAdapter> pump(
      WidgetTester tester,
      SmsTab tab, {
      Role role = Role.manager,
      int? centerId,
      int detailsStatus = 200,
      int Function()? summaryStatus,
      Size size = const Size(400, 2400),
      double textScale = 1,
    }) async {
      final adapter = FakeHttpAdapter((options) async {
        final path = options.path;
        if (path == '/sms/summary') {
          return jsonBody({
            'data': _summary,
          }, statusCode: summaryStatus?.call() ?? 200);
        }
        if (path == '/sms/balance/transactions') {
          return jsonBody(_page([_movement, _grant]));
        }
        if (path == '/sms/logs/7') {
          return jsonBody({'data': _details}, statusCode: detailsStatus);
        }
        if (path == '/sms/logs/5') {
          return jsonBody({
            'data': {
              ..._details,
              'id': 5,
              'text': 'Первая SMS',
              'resendOfLogId': null,
            },
          });
        }
        return jsonBody(_page([_details]));
      });
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        SmsScreen(initialTab: tab),
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(false),
          currentRoleProvider.overrideWithValue(role),
          centerIdFilterProvider.overrideWithValue(centerId),
          effectiveCenterIdProvider.overrideWithValue(centerId ?? 3),
        ],
        scaffold: false,
      );
      return adapter;
    }

    testWidgets('the summary: figures, a chart, events and sources', (
      tester,
    ) async {
      await pump(tester, SmsTab.summary);
      expect(find.text('Списано SMS'), findsOneWidget);
      expect(find.byType(AppColumnsChart), findsOneWidget);
      expect(find.text('За период'), findsOneWidget);
      expect(find.text('Отправлено 30'), findsOneWidget);
      // Nothing waits in the queue: no such line in the legend.
      expect(find.textContaining('В очереди'), findsNothing);
      expect(find.text('Другое'), findsOneWidget);
      // 40 SMS are left: the blocked ones are history.
      expect(find.textContaining('закончился SMS-баланс'), findsNothing);
    });

    testWidgets('a tap on a column shows its day, a second one lets it go', (
      tester,
    ) async {
      await pump(tester, SmsTab.summary);
      final plot = tester.getRect(
        find.descendant(
          of: find.byType(AppColumnsChart),
          matching: find.byType(LayoutBuilder),
        ),
      );
      final last = Offset(plot.right - 10, plot.center.dy);
      await tester.tapAt(last);
      await tester.pump();
      expect(find.text('12.12.2026'), findsOneWidget);
      expect(find.text('Отправлено 20'), findsOneWidget);
      expect(find.text('Ошибки 3'), findsOneWidget);

      await tester.tapAt(last);
      await tester.pump();
      expect(find.text('За период'), findsOneWidget);

      // A finger led along the chart picks the day under it.
      await tester.timedDragFrom(
        last,
        Offset(-plot.width + 20, 0),
        const Duration(milliseconds: 200),
      );
      await tester.pump();
      expect(find.text('10.12.2026'), findsOneWidget);
    });

    testWidgets('the balance: how long it lasts and its movements', (
      tester,
    ) async {
      final adapter = await pump(tester, SmsTab.balance);
      expect(find.text('40 SMS'), findsOneWidget);
      expect(find.textContaining('В среднем за день: 2.7'), findsOneWidget);
      expect(find.text('+500'), findsOneWidget);
      expect(find.text('−2'), findsOneWidget);

      await tester.tap(find.text('Операция'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Возврат').last);
      await tester.pumpAndSettle();
      final request = adapter.requests.last;
      expect(request.path, '/sms/balance/transactions');
      expect(request.queryParameters['ledgerType'], 2);
      expect(request.queryParameters['from'], isNotNull);
    });

    testWidgets('the balance that did not load says so and is asked again', (
      tester,
    ) async {
      var status = 500;
      await pump(tester, SmsTab.balance, summaryStatus: () => status);
      // The movements are a request of their own: they are there.
      expect(find.text('−2'), findsOneWidget);
      expect(find.text('40 SMS'), findsNothing);

      status = 200;
      await tester.tap(find.text(_l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text('40 SMS'), findsOneWidget);
    });

    for (final tab in [SmsTab.balance, SmsTab.summary]) {
      testWidgets('$tab: a small phone with the largest font', (tester) async {
        await pump(tester, tab, size: const Size(360, 640), textScale: 2);
        expect(tester.takeException(), isNull);
        if (tab == SmsTab.balance) {
          // The figure scrolls away, the movements are reached.
          await tester.dragUntilVisible(
            find.text('+500'),
            find.byType(CustomScrollView),
            const Offset(0, -200),
          );
        } else {
          await tester.fling(
            find.byType(ListView),
            const Offset(0, -3000),
            3000,
          );
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a charge opens its SMS with the whole story', (tester) async {
      await pump(tester, SmsTab.balance);
      await tester.tap(find.text('−2'));
      await tester.pumpAndSettle();
      expect(find.text('Ахмад Шоев'), findsOneWidget);
      expect(
        find.text('Частей: 2 · символов: 96 · списано: 2'),
        findsOneWidget,
      );
      expect(find.text('Принято провайдером'), findsOneWidget);
      expect(find.text('English A1'), findsOneWidget);
      expect(find.byType(SmsMovementRow), findsWidgets);

      await tester.tap(find.textContaining('Открыть первую SMS'));
      await tester.pumpAndSettle();
      expect(find.text('Первая SMS'), findsOneWidget);
    });

    testWidgets('the details that did not load say so and are asked again', (
      tester,
    ) async {
      final adapter = await pump(tester, SmsTab.log, detailsStatus: 500);
      await tester.tap(find.text('Ахмад Шоев'));
      await tester.pumpAndSettle();
      // The row is still there with what it knows.
      expect(find.text('Салом! Пардохт қабул шуд.'), findsOneWidget);
      expect(find.text('Не удалось загрузить SMS'), findsOneWidget);
      final before = adapter.requests.length;
      await tester.tap(find.text(_l10n.retry));
      await tester.pumpAndSettle();
      expect(adapter.requests.length, before + 1);
    });

    testWidgets('a SuperAdmin on every branch is asked to pick one', (
      tester,
    ) async {
      final adapter = await pump(tester, SmsTab.balance, role: Role.superAdmin);
      expect(find.textContaining('по одному филиалу'), findsOneWidget);
      expect(
        adapter.requests.where((r) => r.path == '/sms/balance/transactions'),
        isEmpty,
      );
    });
  });
}
