import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/subscription/domain/subscription_status.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/widgets/subscription_alert.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

Map<String, Object?> _answer({int status = 0, int sms = 500}) => {
  'statusCode': 200,
  'data': {
    'status': status,
    'expiresAt': '2026-11-01T00:00:00+00:00',
    'graceUntil': '2026-11-11T00:00:00+00:00',
    'studentCapacity': 300,
    'studentsUsed': 214,
    'smsBalance': sms,
    'smsLowThreshold': 100,
  },
};

ProviderContainer _container(FakeHttpAdapter adapter, Role role) {
  final container = ProviderContainer(
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      currentUserProvider.overrideWithValue(
        AuthUser(id: '1', fullName: 'A', role: role),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('the model: what needs attention and the student limit', () {
    const fine = SubscriptionStatus(
      studentsUsed: 9,
      smsBalance: 500,
      smsLowThreshold: 100,
    );
    expect(fine.needsAttention, isFalse);
    expect(fine.studentLimitReached, isFalse);

    const full = SubscriptionStatus(studentCapacity: 5, studentsUsed: 5);
    expect(full.studentLimitReached, isTrue);
    expect(full.isSmsLow, isTrue);
  });

  test(
    'read-only from the status locks the app, an active one lifts it',
    () async {
      var status = 2;
      final adapter = FakeHttpAdapter(
        (_) async => jsonBody(_answer(status: status)),
      );
      final container = _container(adapter, Role.manager)
        ..listen(subscriptionStatusProvider, (_, _) {});

      await container.read(subscriptionStatusProvider.future);
      expect(container.read(isReadOnlyProvider), isTrue);
      expect(adapter.requests.single.path, '/Subscription/status');

      status = 0;
      container.invalidate(subscriptionStatusProvider);
      await container.read(subscriptionStatusProvider.future);
      expect(container.read(isReadOnlyProvider), isFalse);
    },
  );

  test('a SuperAdmin never asks', () async {
    final adapter = FakeHttpAdapter.json(_answer());
    final container = _container(adapter, Role.superAdmin);

    expect(await container.read(subscriptionStatusProvider.future), isNull);
    expect(adapter.requests, isEmpty);
  });

  testWidgets('the alert: few SMS, a tap shows the details', (tester) async {
    await pumpApp(
      tester,
      const SubscriptionAlert(),
      overrides: [
        subscriptionStatusProvider.overrideWith(
          (ref) async => SubscriptionStatus.fromJson(
            _answer(sms: 40)['data']! as Map<String, dynamic>,
          ),
        ),
      ],
    );

    expect(find.text('Мало SMS: осталось 40'), findsOneWidget);
    await tester.tap(find.text('Мало SMS: осталось 40'));
    await tester.pumpAndSettle();
    expect(find.text('214 из 300'), findsOneWidget);
  });

  testWidgets('nothing to say takes no place', (tester) async {
    await pumpApp(
      tester,
      const SubscriptionAlert(),
      overrides: [
        subscriptionStatusProvider.overrideWith(
          (ref) async => SubscriptionStatus.fromJson(
            _answer()['data']! as Map<String, dynamic>,
          ),
        ),
      ],
    );

    expect(find.byType(Text), findsNothing);
  });
}
