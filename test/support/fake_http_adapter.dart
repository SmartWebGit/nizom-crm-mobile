import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers dio requests in tests without a network: every request goes to [handler], and the
/// adapter keeps the options of each one in [requests] so a test can check headers and paths.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  /// Always answers [statusCode] with [body] encoded as JSON.
  factory FakeHttpAdapter.json(Object? body, {int statusCode = 200}) =>
      FakeHttpAdapter((_) async => jsonBody(body, statusCode: statusCode));

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

/// A JSON response body with the right content type, so dio decodes it into a map or a list.
ResponseBody jsonBody(Object? body, {int statusCode = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

/// A [Dio] on [adapter] with a fixed base URL: tests never need the real one.
Dio fakeDio(FakeHttpAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://test.local/api'))
      ..httpClientAdapter = adapter;
