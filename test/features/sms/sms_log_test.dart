import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_preview.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_settings.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_campaign_new_screen.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

Map<String, Object?> _page(List<Map<String, Object?>> rows) => {
  'pageNumber': 1,
  'pageSize': 12,
  'totalPages': 1,
  'totalRecords': rows.length,
  'data': rows,
};

final _log = {
  'id': 7,
  'status': 1,
  'text': 'Салом! Пардохт қабул шуд.',
  'phoneNumber': '992900101044',
  'eventType': 5,
  'source': 0,
  'recipientName': 'Ахмад Шоев',
  'studentId': 39,
  'deliveryStatus': 1,
  'parts': 2,
  'chargedParts': 0,
  'canResend': true,
  'createdAt': '2026-12-10T05:00:00Z',
};

final _campaign = {
  'id': 3,
  'status': 1,
  'text': 'Завтра занятий нет',
  'audience': {
    'type': 1,
    'names': ['English A1'],
  },
  'total': 10,
  'queued': 4,
  'sent': 6,
  'totalRecipients': 10,
  'initiatedByName': 'Менеджер Карим',
};

final _preview = {
  'data': {
    'recipients': 4,
    'canSend': true,
    'placeholders': ['full_name', 'debt_amount'],
    'maxPartsPerRecipient': 1,
    'totalParts': 4,
    'chargesCenterBalance': true,
    'centerBalance': 52,
    'problems': <Object>[],
    'warnings': [
      {'field': 'balance', 'message': 'Останется 48 SMS'},
    ],
    'sample': [
      {'name': 'Ахмад Шоев', 'text': 'Ахмад, долг 600', 'skipReason': null},
    ],
  },
};

void main() {
  group('domain', () {
    test('a log row reads its status, event, delivery and resend', () {
      final log = SmsLog.fromJson(_log);
      expect(log.status, SmsLogStatus.failed);
      expect(log.event, SmsEventType.walletTopUp);
      expect(log.deliveryStatus, SmsDeliveryStatus.delivered);
      expect(log.canResend, isTrue);
      expect(log.resendOfLogId, isNull);
    });

    test('a campaign reads its audience and counters', () {
      final campaign = SmsCampaign.fromJson(_campaign);
      expect(campaign.status, SmsCampaignStatus.sending);
      expect(campaign.status.canCancel, isTrue);
      expect(campaign.audienceType, SmsAudienceType.groups);
      expect(campaign.audienceNames, ['English A1']);
      expect(campaign.counters.sent, 6);
    });

    test('the preview tells the balance after', () {
      final preview = SmsCampaignPreview.fromJson(
        _preview['data']! as Map<String, dynamic>,
      );
      expect(preview.balanceAfter, 48);
      expect(preview.warnings.single.field, 'balance');
    });

    test('the draft body: audience by kind, the time with the zone', () {
      final draft = SmsCampaignDraft(
        ids: const {12, 15},
        text: 'Салом',
        scheduledAt: DateTime(2026, 10, 20, 8),
      );
      final json = draft.toJson(centerId: 3, idempotencyKey: 'k');
      expect(json['audience'], {
        'type': 1,
        'ids': [12, 15],
        'recipients': 0,
        'onlyActive': true,
      });
      expect(json['scheduledAt'], '2026-10-20T08:00:00+05:00');
      expect(json['idempotencyKey'], 'k');
      const phones = SmsCampaignDraft(
        type: SmsAudienceType.phoneNumbers,
        phoneNumbers: '900101044, 900101045\n+992 900 10 10 46',
      );
      expect(phones.toJson()['audience'], {
        'type': 7,
        'phoneNumbers': ['900101044', '900101045', '+992 900 10 10 46'],
      });
    });

    test('limits go with seconds and without quiet hours as nulls', () {
      const settings = SmsCampaignSettings(
        dailySmsLimit: 500,
        quietHoursStart: '21:00',
        quietHoursEnd: '08:00',
      );
      expect(settings.toJson(), {
        'dailySmsLimit': 500,
        'maxPartsPerMessage': 6,
        'quietHoursStart': '21:00:00',
        'quietHoursEnd': '08:00:00',
      });
      expect(
        SmsCampaignSettings.fromJson({'quietHoursStart': '21:00:00'})
            .quietHoursStart,
        '21:00',
      );
    });
  });

  group('screens', () {
    Future<FakeHttpAdapter> pump(
      WidgetTester tester,
      Widget screen, {
      Role role = Role.manager,
    }) async {
      final adapter = FakeHttpAdapter((options) async {
        final path = options.path;
        if (path == '/sms/logs') return jsonBody(_page([_log]));
        if (path == '/sms/logs/7') return jsonBody({'data': _log});
        if (path == '/sms/campaigns') return jsonBody(_page([_campaign]));
        if (path == '/sms/campaigns/preview') return jsonBody(_preview);
        if (path == '/sms/campaign-settings') {
          return jsonBody({
            'data': {'dailySmsLimit': null, 'maxPartsPerMessage': 6},
          });
        }
        if (path == '/sms/summary') {
          return jsonBody({
            'data': {
              'totals': {'total': 20, 'sent': 15, 'delivered': 12, 'failed': 2},
              'balance': {'balance': 40, 'lowThreshold': 50, 'isLow': true},
            },
          });
        }
        return jsonBody({'data': _campaign});
      });
      await tester.binding.setSurfaceSize(const Size(400, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        screen,
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(false),
          currentRoleProvider.overrideWithValue(role),
          centerIdFilterProvider.overrideWithValue(null),
          effectiveCenterIdProvider.overrideWithValue(3),
        ],
      );
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('the log shows the numbers, the SMS and why it failed', (
      tester,
    ) async {
      final adapter = await pump(tester, const SmsScreen());
      final logs = adapter.requests.firstWhere((r) => r.path == '/sms/logs');
      expect(logs.queryParameters['from'], isNotNull);
      expect(find.text('Ахмад Шоев'), findsOneWidget);
      expect(find.text('Ошибка'), findsOneWidget);
      expect(find.textContaining('Баланс ниже порога'), findsOneWidget);

      await tester.tap(find.text('Ахмад Шоев'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Оператор не принял'), findsOneWidget);
    });

    testWidgets('a filter reloads the log with its number', (tester) async {
      final adapter = await pump(tester, const SmsScreen());
      await tester.tap(find.text('Статус'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ошибка').last);
      await tester.pumpAndSettle();
      expect(adapter.requests.last.path, '/sms/logs');
      expect(adapter.requests.last.queryParameters['status'], 1);
    });

    testWidgets('a failed SMS is sent again after a question', (tester) async {
      final adapter = await pump(tester, const SmsScreen());
      await tester.tap(find.text('Ахмад Шоев'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Отправить заново'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Отправить заново').last);
      await tester.pumpAndSettle();
      final post = adapter.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/sms/logs/7/resend');
    });

    testWidgets('a running campaign is cancelled from its sheet', (
      tester,
    ) async {
      final adapter = await pump(tester, const SmsScreen());
      await tester.tap(find.text('Рассылки'));
      await tester.pumpAndSettle();
      expect(find.text('Обработано 6 из 10'), findsOneWidget);
      await tester.tap(find.text('Группы'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Отменить рассылку'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Отменить рассылку').last);
      await tester.pumpAndSettle();
      final post = adapter.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/sms/campaigns/3/cancel');
    });

    testWidgets('a new campaign shows the cost and goes with one key', (
      tester,
    ) async {
      final adapter = await pump(
        tester,
        const SmsCampaignNewScreen(
          initial: SmsCampaignDraft(
            type: SmsAudienceType.debtors,
            text: 'Салом',
          ),
        ),
      );
      expect(find.text('52 → 48 SMS'), findsOneWidget);
      expect(find.text('Останется 48 SMS'), findsOneWidget);
      expect(find.text('Ахмад, долг 600'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, 'Отправить'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Отправить').last);
      await tester.pumpAndSettle();

      final post = adapter.requests.firstWhere(
        (r) => r.method == 'POST' && r.path == '/sms/campaigns',
      );
      final body = post.data as Map<String, dynamic>;
      expect(body['audience'], {
        'type': 4,
        'recipients': 0,
        'onlyActive': true,
      });
      expect(body['text'], 'Салом');
      expect(body['idempotencyKey'], isNotEmpty);
    });

    testWidgets('the limits are saved by a Manager', (tester) async {
      final adapter = await pump(tester, const SmsScreen());
      await tester.tap(find.byTooltip('Ограничения рассылок'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(1), '300');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
      await tester.pumpAndSettle();
      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      expect(put.path, '/sms/campaign-settings');
      expect((put.data as Map<String, dynamic>)['dailySmsLimit'], 300);
    });

    testWidgets('a SuperAdmin only reads the limits', (tester) async {
      await pump(tester, const SmsScreen(), role: Role.superAdmin);
      await tester.tap(find.byTooltip('Ограничения рассылок'));
      await tester.pumpAndSettle();
      expect(find.textContaining('настраивает сам филиал'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Сохранить'), findsNothing);
    });
  });
}
