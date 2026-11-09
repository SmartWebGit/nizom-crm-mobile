import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/token_storage.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';

class _FakeTokenStorage extends TokenStorage {
  String? _token;
  @override
  Future<String?> read() async => _token;
  @override
  Future<void> write(String token) async => _token = token;
  @override
  Future<void> clear() async => _token = null;
}

class _TestErrorHandler extends ErrorInterceptorHandler {
  Response? resolvedResponse;
  DioException? nextError;

  @override
  void resolve(Response response) {
    resolvedResponse = response;
  }

  @override
  void next(DioException err) {
    nextError = err;
  }

  @override
  void reject(DioException err, [bool? callNext]) {
    nextError = err;
  }
}

void main() {
  group('SubscriptionController', () {
    test('initial state is not read-only', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(subscriptionProvider);
      expect(state.isReadOnly, isFalse);
      expect(state.expiresAt, isNull);
      expect(state.graceUntil, isNull);
      expect(container.read(isReadOnlyProvider), isFalse);
    });

    test('setForcedSuspension marks as read-only and sets dates', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(subscriptionProvider.notifier)
          .setForcedSuspension(
            expiresAt: '2026-11-01T00:00:00Z',
            graceUntil: '2026-11-05T00:00:00Z',
          );

      final state = container.read(subscriptionProvider);
      expect(state.isReadOnly, isTrue);
      expect(state.expiresAt, '2026-11-01T00:00:00Z');
      expect(state.graceUntil, '2026-11-05T00:00:00Z');
      expect(container.read(isReadOnlyProvider), isTrue);
    });

    test('copyWith can clear expiresAt and graceUntil independently', () {
      const initial = SubscriptionState(
        isReadOnly: true,
        expiresAt: '2026-11-01',
        graceUntil: '2026-11-07',
      );

      final clearedExpires = initial.copyWith(clearExpiresAt: true);
      expect(clearedExpires.expiresAt, isNull);
      expect(clearedExpires.graceUntil, '2026-11-07');
      expect(clearedExpires.isReadOnly, isTrue);

      final clearedGrace = initial.copyWith(clearGraceUntil: true);
      expect(clearedGrace.expiresAt, '2026-11-01');
      expect(clearedGrace.graceUntil, isNull);
      expect(clearedGrace.isReadOnly, isTrue);
    });

    test('setIsReadOnly toggles read-only mode', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(subscriptionProvider.notifier).setIsReadOnly(true);
      expect(container.read(subscriptionProvider).isReadOnly, isTrue);

      container.read(subscriptionProvider.notifier).setIsReadOnly(false);
      expect(container.read(subscriptionProvider).isReadOnly, isFalse);
    });

    test('clearForcedSuspension resets expiration dates', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(subscriptionProvider.notifier)
          .setForcedSuspension(
            expiresAt: '2026-11-01T00:00:00Z',
            graceUntil: '2026-11-05T00:00:00Z',
          );
      container.read(subscriptionProvider.notifier).clearForcedSuspension();

      final state = container.read(subscriptionProvider);
      expect(state.expiresAt, isNull);
      expect(state.graceUntil, isNull);
    });

    test('reset resets entire subscription state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(subscriptionProvider.notifier)
          .setForcedSuspension(expiresAt: '2026-11-01T00:00:00Z');
      container.read(subscriptionProvider.notifier).reset();

      final state = container.read(subscriptionProvider);
      expect(state.isReadOnly, isFalse);
      expect(state.expiresAt, isNull);
    });

    test('after signOut isReadOnly is reset to false', () async {
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(_FakeTokenStorage()),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(subscriptionProvider.notifier)
          .setForcedSuspension(expiresAt: '2026-11-01T00:00:00Z');
      expect(container.read(isReadOnlyProvider), isTrue);

      await container.read(authControllerProvider.notifier).signOut();

      expect(container.read(isReadOnlyProvider), isFalse);
      expect(container.read(subscriptionProvider).isReadOnly, isFalse);
    });
  });

  group('SubscriptionInterceptor', () {
    test('calls onSuspended on 402 with SUBSCRIPTION_SUSPENDED code', () {
      String? caughtExpiresAt;
      String? caughtGraceUntil;

      final interceptor = SubscriptionInterceptor(
        onSuspended: (expiresAt, graceUntil) {
          caughtExpiresAt = expiresAt;
          caughtGraceUntil = graceUntil;
        },
      );

      final requestOptions = RequestOptions(path: '/some/path');
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 402,
          data: {
            'code': 'SUBSCRIPTION_SUSPENDED',
            'expiresAt': '2026-11-01T00:00:00Z',
            'graceUntil': '2026-11-07T00:00:00Z',
          },
        ),
      );

      final handler = _TestErrorHandler();
      interceptor.onError(dioException, handler);

      expect(caughtExpiresAt, '2026-11-01T00:00:00Z');
      expect(caughtGraceUntil, '2026-11-07T00:00:00Z');
      expect(handler.nextError, dioException);
    });

    test('ignores non-402 or other codes', () {
      var suspendedCalled = false;
      final interceptor = SubscriptionInterceptor(
        onSuspended: (_, _) {
          suspendedCalled = true;
        },
      );

      final requestOptions = RequestOptions(path: '/some/path');
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 403,
          data: {'code': 'OTHER_CODE'},
        ),
      );

      final handler = _TestErrorHandler();
      interceptor.onError(dioException, handler);

      expect(suspendedCalled, isFalse);
    });
  });
}
