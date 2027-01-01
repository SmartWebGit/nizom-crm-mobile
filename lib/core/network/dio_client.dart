import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_token_manager.dart';
import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/network/auth_interceptor.dart';
import 'package:nizom_crm_mobile/core/network/get_retry_interceptor.dart';
import 'package:nizom_crm_mobile/core/network/idempotency_interceptor.dart';
import 'package:nizom_crm_mobile/core/network/language_interceptor.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_interceptor.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_provider.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';

Dio _newDio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ),
  );
  return dio
    ..interceptors.add(
      LanguageInterceptor(() => ref.read(localeProvider).languageCode),
    )
    ..interceptors.add(
      NetworkGateInterceptor(
        onServerReached: () =>
            ref.read(networkGateProvider.notifier).reportServerReached(),
        onTransportFailure: () =>
            ref.read(networkGateProvider.notifier).reportTransportFailure(),
      ),
    );
}

/// The only way to reach the server for signed-in requests. Screens never use it directly:
/// screen -> provider -> repository -> this client.
final dioProvider = Provider<Dio>((ref) {
  final dio = _newDio(ref);
  dio.interceptors.add(
    AuthInterceptor(
      tokens: ref.read(authTokenManagerProvider),
      // Looked up lazily: the auth controller is built on top of the clients.
      onSessionExpired: () =>
          ref.read(authControllerProvider.notifier).handleUnauthorized(),
      retry: dio.fetch,
    ),
  );
  dio.interceptors.add(IdempotencyInterceptor(dio: dio));
  dio.interceptors.add(GetRetryInterceptor(dio: dio));
  dio.interceptors.add(
    SubscriptionInterceptor(
      onSuspended: (expiresAt, graceUntil) {
        ref
            .read(subscriptionProvider.notifier)
            .setForcedSuspension(expiresAt: expiresAt, graceUntil: graceUntil);
      },
    ),
  );
  return dio;
});

/// For anonymous endpoints (login, token refresh): no token, and a 401 here means "wrong
/// credentials" or "dead refresh token", not "refresh and repeat", so there is no auth interceptor.
final publicDioProvider = Provider<Dio>(_newDio);
