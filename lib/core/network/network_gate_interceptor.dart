import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Tells [NetworkGateController] when real traffic either reaches the server (any HTTP response,
/// including 4xx/5xx) or fails at the transport level (`connectionError` / `connectionTimeout`
/// with no HTTP response — e.g. Wi-Fi connected to a router without internet).
class NetworkGateInterceptor extends Interceptor {
  NetworkGateInterceptor({
    required this.onServerReached,
    required this.onTransportFailure,
  });

  final VoidCallback onServerReached;
  final VoidCallback onTransportFailure;

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    onServerReached();
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response != null) {
      onServerReached();
    } else if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      onTransportFailure();
    }
    handler.next(err);
  }
}
