import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/network/idempotency_interceptor.dart';

class _MockAdapter implements HttpClientAdapter {
  _MockAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('UUIDv4 createIdempotencyKey', () {
    test('matches RFC 4122 version 4 UUID specification', () {
      final key = createIdempotencyKey();
      expect(key.length, 36);

      final uuidRegex = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      expect(uuidRegex.hasMatch(key), isTrue);
      // Version 4 nibble
      expect(key[14], '4');
      // Variant 1 nibble
      expect(['8', '9', 'a', 'b'].contains(key[19]), isTrue);
    });

    test('generates 1000 unique keys without collision', () {
      final keys = <String>{};
      for (var i = 0; i < 1000; i++) {
        final key = createIdempotencyKey();
        keys.add(key);
      }
      expect(keys.length, 1000);
    });
  });

  group('Request option helpers', () {
    test('withIdempotencyKey adds Idempotency-Key header', () {
      final options = withIdempotencyKey('test-uuid-key');
      expect(options.headers?[idempotencyHeader], 'test-uuid-key');
    });

    test(
      'withConcurrentUpdateRetry sets retryOnConcurrentUpdate extra flag',
      () {
        final options = withConcurrentUpdateRetry();
        expect(options.extra?[retryOnConcurrentUpdateExtraKey], isTrue);
      },
    );
  });

  group('IdempotencyInterceptor retry behavior', () {
    test(
      'retries 409 IDEMPOTENCY_IN_PROGRESS with key and succeeds on attempt 2',
      () async {
        var callCount = 0;
        final delays = <Duration>[];

        final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
        dio.httpClientAdapter = _MockAdapter((options) async {
          callCount++;
          if (callCount == 1) {
            return ResponseBody.fromString(
              jsonEncode({'code': 'IDEMPOTENCY_IN_PROGRESS'}),
              409,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode({'success': true}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        dio.interceptors.add(
          IdempotencyInterceptor(
            dio: dio,
            delayFn: (duration) async {
              delays.add(duration);
            },
          ),
        );

        final response = await dio.post(
          '/finance/pay',
          data: {'amount': 100},
          options: withIdempotencyKey('key-123'),
        );

        expect(response.statusCode, 200);
        expect(callCount, 2);
        expect(delays.length, 1);
        expect(delays.first.inMilliseconds, 1000);
      },
    );

    test('stops after max 3 attempts on persistent 409', () async {
      var callCount = 0;
      final delays = <Duration>[];

      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
      dio.httpClientAdapter = _MockAdapter((options) async {
        callCount++;
        return ResponseBody.fromString(
          jsonEncode({'code': 'IDEMPOTENCY_IN_PROGRESS'}),
          409,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(
        IdempotencyInterceptor(
          dio: dio,
          delayFn: (duration) async {
            delays.add(duration);
          },
        ),
      );

      await expectLater(
        dio.post('/finance/pay', options: withIdempotencyKey('key-123')),
        throwsA(isA<DioException>()),
      );

      // Total attempts made must be exactly 3
      expect(callCount, 3);
      expect(delays.length, 2);
    });

    test('does NOT retry 409 without key or retryOnConcurrentUpdate', () async {
      var callCount = 0;

      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
      dio.httpClientAdapter = _MockAdapter((options) async {
        callCount++;
        return ResponseBody.fromString(
          jsonEncode({'code': 'IDEMPOTENCY_IN_PROGRESS'}),
          409,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(IdempotencyInterceptor(dio: dio));

      await expectLater(dio.post('/finance/pay'), throwsA(isA<DioException>()));

      expect(callCount, 1);
    });

    test(
      'retries 409 CONCURRENT_UPDATE with withConcurrentUpdateRetry()',
      () async {
        var callCount = 0;
        final delays = <Duration>[];

        final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
        dio.httpClientAdapter = _MockAdapter((options) async {
          callCount++;
          if (callCount == 1) {
            return ResponseBody.fromString(
              jsonEncode({'code': 'CONCURRENT_UPDATE'}),
              409,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode({'success': true}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        dio.interceptors.add(
          IdempotencyInterceptor(
            dio: dio,
            delayFn: (duration) async {
              delays.add(duration);
            },
          ),
        );

        final response = await dio.post(
          '/finance/discount',
          options: withConcurrentUpdateRetry(),
        );

        expect(response.statusCode, 200);
        expect(callCount, 2);
        expect(delays.length, 1);
        expect(delays.first.inMilliseconds, 500);
      },
    );

    test('does NOT retry 409 IDEMPOTENCY_IN_PROGRESS when only retryOnConcurrentUpdate is set', () async {
      var callCount = 0;

      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
      dio.httpClientAdapter = _MockAdapter((options) async {
        callCount++;
        return ResponseBody.fromString(
          jsonEncode({'code': 'IDEMPOTENCY_IN_PROGRESS'}),
          409,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(IdempotencyInterceptor(dio: dio));

      await expectLater(
        dio.post('/finance/discount', options: withConcurrentUpdateRetry()),
        throwsA(isA<DioException>()),
      );

      expect(callCount, 1);
    });

    test('key + connectionError twice, succeeds on attempt 3: 3 calls, same key, delays 1000 and 2000', () async {
      var callCount = 0;
      final delays = <Duration>[];
      final recordedKeys = <String?>[];

      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
      dio.httpClientAdapter = _MockAdapter((options) async {
        callCount++;
        recordedKeys.add(options.headers[idempotencyHeader]?.toString());
        if (callCount < 3) {
          throw DioException(
            requestOptions: options,
            error: 'Connection refused',
            type: DioExceptionType.connectionError,
          );
        }
        return ResponseBody.fromString(
          jsonEncode({'success': true}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(
        IdempotencyInterceptor(
          dio: dio,
          delayFn: (duration) async {
            delays.add(duration);
          },
        ),
      );

      final response = await dio.post(
        '/finance/pay',
        options: withIdempotencyKey('key-retry-123'),
      );

      expect(response.statusCode, 200);
      expect(callCount, 3);
      expect(recordedKeys, ['key-retry-123', 'key-retry-123', 'key-retry-123']);
      expect(delays.length, 2);
      expect(delays[0].inMilliseconds, 1000);
      expect(delays[1].inMilliseconds, 2000);
    });

    test(
      'key + connectionError always: exactly 3 calls, then throws error',
      () async {
        var callCount = 0;
        final delays = <Duration>[];

        final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
        dio.httpClientAdapter = _MockAdapter((options) async {
          callCount++;
          throw DioException(
            requestOptions: options,
            error: 'Connection refused',
            type: DioExceptionType.connectionError,
          );
        });

        dio.interceptors.add(
          IdempotencyInterceptor(
            dio: dio,
            delayFn: (duration) async {
              delays.add(duration);
            },
          ),
        );

        await expectLater(
          dio.post('/finance/pay', options: withIdempotencyKey('key-123')),
          throwsA(isA<DioException>()),
        );

        expect(callCount, 3);
        expect(delays.length, 2);
        expect(delays[0].inMilliseconds, 1000);
        expect(delays[1].inMilliseconds, 2000);
      },
    );

    test('no key + connectionError: exactly 1 call, no retry', () async {
      var callCount = 0;

      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
      dio.httpClientAdapter = _MockAdapter((options) async {
        callCount++;
        throw DioException(
          requestOptions: options,
          error: 'Connection refused',
          type: DioExceptionType.connectionError,
        );
      });

      dio.interceptors.add(IdempotencyInterceptor(dio: dio));

      await expectLater(dio.post('/finance/pay'), throwsA(isA<DioException>()));

      expect(callCount, 1);
    });

    test('key + cancel: exactly 1 call, never retried', () async {
      var callCount = 0;

      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
      dio.httpClientAdapter = _MockAdapter((options) async {
        callCount++;
        throw DioException(
          requestOptions: options,
          error: 'Request cancelled',
          type: DioExceptionType.cancel,
        );
      });

      dio.interceptors.add(IdempotencyInterceptor(dio: dio));

      await expectLater(
        dio.post('/finance/pay', options: withIdempotencyKey('key-123')),
        throwsA(isA<DioException>()),
      );

      expect(callCount, 1);
    });

    test('key + connectionTimeout / receiveTimeout behaves as connection loss and retries', () async {
      var callCount = 0;
      final delays = <Duration>[];

      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
      dio.httpClientAdapter = _MockAdapter((options) async {
        callCount++;
        if (callCount == 1) {
          throw DioException(
            requestOptions: options,
            error: 'Connection timed out',
            type: DioExceptionType.connectionTimeout,
          );
        } else if (callCount == 2) {
          throw DioException(
            requestOptions: options,
            error: 'Receive timed out',
            type: DioExceptionType.receiveTimeout,
          );
        }
        return ResponseBody.fromString(
          jsonEncode({'success': true}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(
        IdempotencyInterceptor(
          dio: dio,
          delayFn: (duration) async {
            delays.add(duration);
          },
        ),
      );

      final response = await dio.post(
        '/finance/pay',
        options: withIdempotencyKey('key-timeout-123'),
      );

      expect(response.statusCode, 200);
      expect(callCount, 3);
      expect(delays.length, 2);
      expect(delays[0].inMilliseconds, 1000);
      expect(delays[1].inMilliseconds, 2000);
    });

    test('does NOT retry non-409 errors (e.g. 400 Bad Request)', () async {
      var callCount = 0;

      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
      dio.httpClientAdapter = _MockAdapter((options) async {
        callCount++;
        return ResponseBody.fromString(
          jsonEncode({'message': 'Bad request'}),
          400,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(IdempotencyInterceptor(dio: dio));

      await expectLater(
        dio.post('/finance/pay', options: withIdempotencyKey('key-123')),
        throwsA(isA<DioException>()),
      );

      expect(callCount, 1);
    });
  });
}
