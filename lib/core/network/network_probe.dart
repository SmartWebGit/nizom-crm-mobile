import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';

/// Checks whether the phone actually reaches the server right now.
typedef NetworkProbe = Future<bool> Function();

const Duration _probeTimeout = Duration(seconds: 4);

/// Live reachability check: verifies OS connectivity first, then (when `API_URL` is configured)
/// sends a lightweight request to [Env.apiBaseUrl] where *any* HTTP status proves the server is
/// reachable. In unit/widget tests without `API_URL`, falls back to [isOnlineProvider].
final networkProbeProvider = Provider<NetworkProbe>((ref) {
  final probeDio = Env.isConfigured
      ? Dio(
          BaseOptions(
            baseUrl: Env.apiBaseUrl,
            connectTimeout: _probeTimeout,
            receiveTimeout: _probeTimeout,
            sendTimeout: _probeTimeout,
            validateStatus: (_) => true,
            // Any body (a proxy page) must not break JSON decoding; no pooled dead sockets.
            responseType: ResponseType.plain,
            persistentConnection: false,
            followRedirects: false,
          ),
        )
      : null;
  if (probeDio != null) {
    ref.onDispose(() => probeDio.close(force: true));
  }

  return () async {
    if (!Env.isConfigured) {
      return ref.read(isOnlineProvider).value ?? true;
    }
    try {
      final results = await Connectivity().checkConnectivity();
      final hasInterface = results.any((r) => r != ConnectivityResult.none);
      if (!hasInterface) return false;
    } on Object {
      // Platform channel unavailable: fall through to HTTP probe.
    }

    try {
      final response = await probeDio!.head<void>('/');
      return response.statusCode != null;
    } on DioException catch (error) {
      return error.response != null;
    } on Object {
      return false;
    }
  };
});
