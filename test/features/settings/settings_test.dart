import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/settings/domain/notification_setting.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_agent.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_settings.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/screens/notification_settings_screen.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/screens/printers_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

final _settings = {
  'data': [
    {
      'type': 'TaskAssigned',
      'name': 'Задача назначена',
      'category': 'Tasks',
      'categoryName': 'Задачи',
      'mandatory': false,
      'isEnabled': true,
    },
    {
      'type': 'CashMoneyRefunded',
      'name': 'Возврат денег клиенту',
      'category': 'CashControl',
      'categoryName': 'Контроль кассы',
      'mandatory': true,
      'isEnabled': true,
    },
  ],
};

final _agents = {
  'data': [
    {
      'id': 3,
      'name': 'Касса 1',
      'printerName': '801P',
      'appVersion': '2.0.0',
      'isOnline': true,
    },
    {
      'id': 4,
      'name': '',
      'machineName': 'FARIDUN',
      'isOnline': false,
      'lastSeenAt': '2026-10-25T09:35:12Z',
    },
  ],
};

final _receipt = {
  'data': {
    'headerTitle': 'РАСИДИ КОШЕЛЁК',
    'companyName': 'Nizom Academy',
    'paperWidthMm': 80,
    'isEnabled': true,
  },
};

void main() {
  group('domain', () {
    test('a notification setting keeps its key and the server words', () {
      final setting = NotificationSetting.fromJson(
        (_settings['data']! as List).last as Map<String, dynamic>,
      );
      expect(setting.type, 'CashMoneyRefunded');
      expect(setting.mandatory, isTrue);
      expect(setting.categoryName, 'Контроль кассы');
    });

    test('a printer without a name takes the computer\'s', () {
      final agent = ReceiptAgent.fromJson(
        (_agents['data']! as List).last as Map<String, dynamic>,
      );
      expect(agent.name, 'FARIDUN');
      expect(agent.isOnline, isFalse);
      expect(agent.lastSeenAt, isNotNull);
    });

    test('receipt settings: empty texts go as null, odd paper is 80', () {
      final settings = ReceiptSettings.fromJson({
        'headerTitle': ' ',
        'companyName': 'Nizom',
        'paperWidthMm': 70,
      });
      expect(settings.paperWidthMm, 80);
      final json = settings.toJson();
      expect(json['headerTitle'], isNull);
      expect(json['companyName'], 'Nizom');
      expect(json['isEnabled'], isTrue);
    });
  });

  group('rights', () {
    test('notifications are the Manager\'s; printers also the Admin\'s', () {
      expect(
        canAccessPath(Role.manager, AppRoutes.notificationSettings),
        isTrue,
      );
      expect(
        canAccessPath(Role.admin, AppRoutes.notificationSettings),
        isFalse,
      );
      expect(canAccessPath(Role.admin, AppRoutes.printers), isTrue);
      expect(canAccessPath(Role.mentor, AppRoutes.printers), isFalse);
    });
  });

  group('screens', () {
    Future<FakeHttpAdapter> pump(
      WidgetTester tester,
      Widget screen, {
      int? branch = 3,
    }) async {
      final adapter = FakeHttpAdapter((options) async {
        final path = options.path;
        if (path == '/notifications/settings') return jsonBody(_settings);
        if (path == '/Center/receipt-agents') return jsonBody(_agents);
        if (path == '/Center/receipt-settings') return jsonBody(_receipt);
        if (path == '/Center/by-id') {
          return jsonBody({
            'data': {'id': 3, 'language': 'tg'},
          });
        }
        if (path.endsWith('/pairing-code')) {
          return jsonBody({
            'data': {'code': '295763', 'expiresAt': '2026-10-25T09:54:27Z'},
          });
        }
        return jsonBody({'data': true});
      });
      await tester.binding.setSurfaceSize(const Size(400, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        screen,
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(false),
          currentRoleProvider.overrideWithValue(Role.manager),
          centerIdFilterProvider.overrideWithValue(null),
          effectiveCenterIdProvider.overrideWithValue(branch),
        ],
      );
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('notifications by section; a switch turns one off', (
      tester,
    ) async {
      final adapter = await pump(tester, const NotificationSettingsScreen());
      expect(find.text('Задачи'), findsOneWidget);
      expect(find.text('Контроль кассы'), findsOneWidget);
      expect(find.text('Обязательное'), findsOneWidget);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      expect(put.path, '/notifications/settings/TaskAssigned');
      expect(put.data, {'enabled': false});
    });

    testWidgets('a required notification is not sent off', (tester) async {
      final adapter = await pump(tester, const NotificationSettingsScreen());
      await tester.tap(find.byType(Switch).last);
      await tester.pumpAndSettle();
      expect(adapter.requests.where((r) => r.method == 'PUT'), isEmpty);
      expect(find.textContaining('нельзя выключить'), findsOneWidget);
    });

    testWidgets('a SuperAdmin without a branch is asked to pick one', (
      tester,
    ) async {
      final adapter = await pump(
        tester,
        const NotificationSettingsScreen(),
        branch: null,
      );
      expect(adapter.requests, isEmpty);
      expect(find.textContaining('Выберите филиал'), findsOneWidget);
    });

    testWidgets('printers show their status and a code connects one', (
      tester,
    ) async {
      final adapter = await pump(tester, const PrintersScreen());
      expect(find.text('Касса 1'), findsOneWidget);
      expect(find.text('На связи'), findsOneWidget);
      expect(find.text('Не на связи'), findsOneWidget);
      expect(find.text('Печать чеков включена'), findsOneWidget);
      expect(find.text('Язык филиала'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, 'Подключить принтер'));
      await tester.pumpAndSettle();
      expect(find.text('295763'), findsOneWidget);
      expect(
        adapter.requests.any((r) => r.path.endsWith('/pairing-code')),
        isTrue,
      );
    });

    testWidgets('a printer prints a test receipt', (tester) async {
      final adapter = await pump(tester, const PrintersScreen());
      await tester.tap(find.text('Касса 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Пробный чек'));
      await tester.pumpAndSettle();
      expect(adapter.requests.last.path, '/Center/receipt-agents/3/test-print');
    });

    testWidgets('a disconnected printer sounds as removed, not as saved', (
      tester,
    ) async {
      final adapter = await pump(tester, const PrintersScreen());
      await tester.tap(find.text('Касса 1'));
      await tester.pumpAndSettle();
      final played = recordSounds();
      final disconnect = find.widgetWithText(AppButton, 'Отключить принтер');
      await tester.tap(disconnect);
      await tester.pumpAndSettle();
      await tester.tap(disconnect.last);
      await tester.pumpAndSettle();

      expect(adapter.requests.any((r) => r.method == 'DELETE'), isTrue);
      expect(played.where((sound) => sound.important), [AppSound.removed]);
    });

    testWidgets('receipt settings are saved with the paper', (tester) async {
      final adapter = await pump(tester, const PrintersScreen());
      await tester.tap(find.text('Настройки чека').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('58 мм'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
      await tester.pumpAndSettle();
      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      final body = put.data as Map<String, dynamic>;
      expect(body['paperWidthMm'], 58);
      expect(body['companyName'], 'Nizom Academy');
    });
  });
}
