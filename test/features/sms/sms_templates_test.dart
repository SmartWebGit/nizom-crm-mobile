import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_segments.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_template.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_templates_screen.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _events = {
  'data': [
    {
      'eventType': 'StudentWelcome',
      'placeholders': ['full_name', 'login'],
    },
    {
      'eventType': 'WalletTopUp',
      'placeholders': ['amount', 'receipt_link'],
    },
    {'eventType': 'SomethingNew', 'placeholders': <String>[]},
  ],
};

Map<String, Object?> _templates({bool all = false}) => {
  'data': [
    {
      'eventType': 'StudentWelcome',
      'isEnabled': true,
      'language': 'tg',
      'customBody': 'Салом, {full_name}!',
      'defaultBody': 'Хуш омадед',
      if (all) 'enabledCentersCount': 2,
      if (all) 'centersCount': 5,
    },
    {
      'eventType': 'WalletTopUp',
      'isEnabled': true,
      'language': 'tg',
      'customBody': null,
      'defaultBody': 'Пополнено {amount}. {receipt_link}',
    },
  ],
};

void main() {
  group('domain', () {
    test(
      'an event reads from its name or number; unknown ones are left out',
      () {
        expect(SmsEventType.parse('WalletTopUp'), SmsEventType.walletTopUp);
        expect(SmsEventType.parse(5), SmsEventType.walletTopUp);
        expect(SmsEventType.parse('Nope'), isNull);
        expect(SmsEventInfo.fromJson({'eventType': 'Nope'}), isNull);
        expect(SmsEventType.payrollPaid.isCashDesk, isTrue);
        expect(SmsEventType.studentWelcome.isCashDesk, isFalse);
      },
    );

    test('a template without its own text uses the standard one', () {
      final template = SmsTemplate.fromJson({
        'isEnabled': false,
        'customBody': '  ',
        'defaultBody': 'Стандарт',
        'enabledCentersCount': 1,
        'centersCount': 3,
      }, SmsEventType.otp);
      expect(template.isUsingDefault, isTrue);
      expect(template.body, 'Стандарт');
      expect(template.isEnabled, isFalse);
      expect(template.isPartlyEnabled, isTrue);
    });

    test('SMS parts: Latin 160/153, Cyrillic 70/67', () {
      expect(smsSegments(''), 0);
      expect(smsSegments('a' * 160), 1);
      expect(smsSegments('a' * 161), 2);
      expect(smsSegments('я' * 70), 1);
      expect(smsSegments('я' * 71), 2);
      expect(smsSegments('я' * 135), 3);
    });
  });

  group('rights', () {
    test('templates and the log are for Admin, Manager and SuperAdmin', () {
      for (final role in [Role.admin, Role.manager, Role.superAdmin]) {
        expect(canAccessPath(role, AppRoutes.smsTemplates), isTrue);
        expect(canAccessPath(role, AppRoutes.sms), isTrue);
      }
      for (final role in [Role.mentor, Role.student, Role.user]) {
        expect(canAccessPath(role, AppRoutes.smsTemplates), isFalse);
        expect(canAccessPath(role, AppRoutes.sms), isFalse);
      }
    });
  });

  group('screen', () {
    Future<FakeHttpAdapter> pump(
      WidgetTester tester, {
      Role role = Role.manager,
      bool all = false,
    }) async {
      final adapter = FakeHttpAdapter((options) async {
        if (options.method != 'GET') return jsonBody({'data': true});
        if (options.path.endsWith('/events')) return jsonBody(_events);
        if (options.path == '/Center/by-id') {
          return jsonBody({
            'data': {'id': 3, 'language': 'tg'},
          });
        }
        return jsonBody(_templates(all: all));
      });
      await tester.binding.setSurfaceSize(const Size(400, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        const SmsTemplatesScreen(),
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(false),
          currentRoleProvider.overrideWithValue(role),
          centerIdFilterProvider.overrideWithValue(all ? null : 3),
          effectiveCenterIdProvider.overrideWithValue(all ? null : 3),
        ],
      );
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('lists the known events with their texts', (tester) async {
      final adapter = await pump(tester);
      final get = adapter.requests.firstWhere(
        (request) => request.path == '/sms-templates',
      );
      expect(get.queryParameters['centerId'], 3);
      expect(find.text('Пополнение кошелька'), findsOneWidget);
      expect(find.text('Салом, {full_name}!'), findsOneWidget);
      expect(find.text('Свой текст'), findsOneWidget);
      expect(find.text('TJ'), findsOneWidget);
      expect(find.text('Тоҷикӣ'), findsOneWidget);
    });

    testWidgets('a new branch language opens the texts in it', (tester) async {
      final adapter = await pump(tester);
      await tester.tap(find.text('Язык филиала'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Русский'));
      await tester.pumpAndSettle();
      final after = adapter.requests.skipWhile((r) => r.method != 'PATCH');
      expect(after.first.path, '/Center/3/language');
      expect(after.map((r) => r.path), contains('/sms-templates'));
    });

    testWidgets('another language reloads the texts in it', (tester) async {
      final adapter = await pump(tester);
      await tester.tap(find.text('RU'));
      await tester.pumpAndSettle();
      expect(adapter.requests.last.queryParameters['language'], 'ru');
    });

    testWidgets('an Admin cannot switch a cash-desk SMS off', (tester) async {
      final adapter = await pump(tester, role: Role.admin);
      await tester.tap(find.byType(Switch).last);
      await tester.pumpAndSettle();
      expect(adapter.requests.where((r) => r.method == 'PATCH'), isEmpty);
      expect(find.textContaining('только управляющий'), findsOneWidget);
    });

    testWidgets('a Manager switches an SMS off', (tester) async {
      final adapter = await pump(tester);
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      final patch = adapter.requests.firstWhere((r) => r.method == 'PATCH');
      expect(patch.path, '/sms-templates/StudentWelcome/toggle');
      expect(patch.queryParameters['enabled'], false);
      expect(patch.queryParameters['centerId'], 3);
    });

    testWidgets('a text is saved in the language on screen', (tester) async {
      final adapter = await pump(tester);
      await tester.tap(find.text('Салом, {full_name}!'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Салом!');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      expect(put.path, '/sms-templates/StudentWelcome');
      expect(put.data, {'body': 'Салом!'});
      expect(put.queryParameters['language'], 'tg');
    });

    testWidgets('a cash-desk text needs the receipt link', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Пополнение кошелька'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Пополнено');
      await tester.pumpAndSettle();
      expect(find.textContaining('без ссылки на чек'), findsOneWidget);
    });

    testWidgets('all branches: counts instead of languages', (tester) async {
      await pump(tester, role: Role.superAdmin, all: true);
      expect(find.text('вкл. в 2 из 5'), findsOneWidget);
      expect(find.text('TJ'), findsNothing);
      expect(find.text('Язык филиала'), findsNothing);
    });
  });
}
