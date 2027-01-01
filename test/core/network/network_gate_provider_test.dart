import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_interceptor.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_probe.dart';

void main() {
  group('NetworkGateController', () {
    testWidgets('starts unblocked when online and ignores brief <2s blips', (
      tester,
    ) async {
      final onlineStream = StreamController<bool>();
      addTearDown(onlineStream.close);

      var probeAlive = true;
      final container = ProviderContainer(
        overrides: [
          isOnlineProvider.overrideWith((_) => onlineStream.stream),
          networkProbeProvider.overrideWithValue(() async => probeAlive),
        ],
      );
      addTearDown(container.dispose);

      // Subscribe so the notifier stays alive and listens to connectivity.
      final states = <NetworkGateState>[];
      container.listen(
        networkGateProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );

      onlineStream.add(true);
      await tester.pump();
      expect(container.read(networkGateProvider).isBlocked, isFalse);

      // Lose connection briefly for 1 second, then recover before 2s settle.
      probeAlive = false;
      onlineStream.add(false);
      await tester.pump(const Duration(seconds: 1));
      expect(container.read(networkGateProvider).isBlocked, isFalse);

      probeAlive = true;
      onlineStream.add(true);
      await tester.pump(const Duration(seconds: 2));
      expect(container.read(networkGateProvider).isBlocked, isFalse);
    });

    testWidgets('blocks immediately when starting offline', (tester) async {
      final container = ProviderContainer(
        overrides: [
          isOnlineProvider.overrideWith((_) => Stream.value(false)),
          networkProbeProvider.overrideWithValue(() async => false),
        ],
      );
      addTearDown(container.dispose);

      container.listen(networkGateProvider, (_, _) {}, fireImmediately: true);
      await tester.pump();

      expect(container.read(networkGateProvider).isBlocked, isTrue);
    });

    testWidgets(
      'blocks after 2s offline and auto-unblocks when OS connectivity returns and probe succeeds',
      (tester) async {
        final onlineStream = StreamController<bool>();
        addTearDown(onlineStream.close);

        var probeAlive = true;
        final container = ProviderContainer(
          overrides: [
            isOnlineProvider.overrideWith((_) => onlineStream.stream),
            networkProbeProvider.overrideWithValue(() async => probeAlive),
          ],
        );
        addTearDown(container.dispose);

        container.listen(networkGateProvider, (_, _) {}, fireImmediately: true);
        onlineStream.add(true);
        await tester.pump();

        probeAlive = false;
        onlineStream.add(false);
        await tester.pump(const Duration(milliseconds: 1900));
        expect(container.read(networkGateProvider).isBlocked, isFalse);

        await tester.pump(const Duration(milliseconds: 200));
        expect(container.read(networkGateProvider).isBlocked, isTrue);

        // OS reports Wi-Fi connected, and server probe succeeds -> auto-unblock.
        probeAlive = true;
        onlineStream.add(true);
        await tester.pump();
        await tester.pump();
        expect(container.read(networkGateProvider).isBlocked, isFalse);
      },
    );

    testWidgets(
      'blocks when Dio reports transport failure and probe confirms no internet (Wi-Fi without internet)',
      (tester) async {
        var probeAlive = false;
        final container = ProviderContainer(
          overrides: [
            isOnlineProvider.overrideWith((_) => Stream.value(true)),
            networkProbeProvider.overrideWithValue(() async => probeAlive),
          ],
        );
        addTearDown(container.dispose);

        container.listen(networkGateProvider, (_, _) {}, fireImmediately: true);
        await tester.pump();
        expect(container.read(networkGateProvider).isBlocked, isFalse);

        container.read(networkGateProvider.notifier).reportTransportFailure();
        await tester.pump(const Duration(seconds: 1));
        expect(container.read(networkGateProvider).isBlocked, isFalse);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
        expect(container.read(networkGateProvider).isBlocked, isTrue);

        // Periodic 5s auto-probe unblocks automatically once internet returns.
        probeAlive = true;
        await tester.pump(const Duration(seconds: 5));
        await tester.pump();
        expect(container.read(networkGateProvider).isBlocked, isFalse);
      },
    );

    testWidgets(
      'retryNow increments checkFailedTick on failure and unblocks on success',
      (tester) async {
        var probeAlive = false;
        final completer = Completer<bool>();
        var useCompleter = true;

        final container = ProviderContainer(
          overrides: [
            isOnlineProvider.overrideWith((_) => Stream.value(false)),
            networkProbeProvider.overrideWithValue(() {
              if (useCompleter) return completer.future;
              return Future.value(probeAlive);
            }),
          ],
        );
        addTearDown(container.dispose);

        container.listen(networkGateProvider, (_, _) {}, fireImmediately: true);
        await tester.pump();
        expect(container.read(networkGateProvider).isBlocked, isTrue);
        expect(container.read(networkGateProvider).checkFailedTick, 0);

        final future1 = container.read(networkGateProvider.notifier).retryNow();
        await tester.pump();
        expect(container.read(networkGateProvider).isChecking, isTrue);

        completer.complete(false);
        final ok1 = await future1;
        await tester.pump();
        expect(ok1, isFalse);
        expect(container.read(networkGateProvider).isChecking, isFalse);
        expect(container.read(networkGateProvider).isBlocked, isTrue);
        expect(container.read(networkGateProvider).checkFailedTick, 1);

        // Now internet comes back and user taps retryNow again.
        useCompleter = false;
        probeAlive = true;
        final ok2 = await container
            .read(networkGateProvider.notifier)
            .retryNow();
        await tester.pump();
        expect(ok2, isTrue);
        expect(container.read(networkGateProvider).isBlocked, isFalse);
      },
    );
  });

  group('NetworkGateController races', () {
    testWidgets('a brief transport failure healed by the server never blocks', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          isOnlineProvider.overrideWith((_) => Stream.value(true)),
          networkProbeProvider.overrideWithValue(() async => false),
        ],
      );
      addTearDown(container.dispose);
      container.listen(networkGateProvider, (_, _) {}, fireImmediately: true);
      await tester.pump();

      final gate = container.read(networkGateProvider.notifier)
        ..reportTransportFailure();
      await tester.pump(const Duration(milliseconds: 800));
      gate.reportServerReached();
      await tester.pump(const Duration(seconds: 3));

      expect(container.read(networkGateProvider).isBlocked, isFalse);
    });

    testWidgets(
      'a slow failing probe cannot re-block after the server answered',
      (tester) async {
        final probe = Completer<bool>();
        final container = ProviderContainer(
          overrides: [
            isOnlineProvider.overrideWith((_) => Stream.value(true)),
            networkProbeProvider.overrideWithValue(() => probe.future),
          ],
        );
        addTearDown(container.dispose);
        container.listen(networkGateProvider, (_, _) {}, fireImmediately: true);
        await tester.pump();

        final gate = container.read(networkGateProvider.notifier)
          ..reportTransportFailure();
        await tester.pump(const Duration(seconds: 2));
        // The probe is in flight; real traffic reaches the server meanwhile.
        gate.reportServerReached();
        probe.complete(false);
        await tester.pump();

        expect(container.read(networkGateProvider).isBlocked, isFalse);
      },
    );

    testWidgets('a stale failed manual retry does not shake or re-block', (
      tester,
    ) async {
      final probe = Completer<bool>();
      final container = ProviderContainer(
        overrides: [
          isOnlineProvider.overrideWith((_) => Stream.value(false)),
          networkProbeProvider.overrideWithValue(() => probe.future),
        ],
      );
      addTearDown(container.dispose);
      container.listen(networkGateProvider, (_, _) {}, fireImmediately: true);
      await tester.pump();
      expect(container.read(networkGateProvider).isBlocked, isTrue);

      final gate = container.read(networkGateProvider.notifier);
      final retry = gate.retryNow();
      await tester.pump();
      gate.reportServerReached();
      probe.complete(false);
      final ok = await retry;
      await tester.pump();

      expect(ok, isTrue);
      final state = container.read(networkGateProvider);
      expect(state.isBlocked, isFalse);
      expect(state.isChecking, isFalse);
      expect(state.checkFailedTick, 0);
    });
  });

  group('NetworkGateInterceptor', () {
    test('timeouts without a response count as transport failures', () {
      var failed = 0;
      final interceptor = NetworkGateInterceptor(
        onServerReached: () {},
        onTransportFailure: () => failed++,
      );
      final options = RequestOptions(path: '/test');
      for (final type in [
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionTimeout,
      ]) {
        interceptor.onError(
          DioException(requestOptions: options, type: type),
          _SwallowErrorHandler(),
        );
      }
      expect(failed, 3);
    });
    test('notifies transport failure only on connection errors without response', () {
      var reached = 0;
      var failed = 0;
      final interceptor = NetworkGateInterceptor(
        onServerReached: () => reached++,
        onTransportFailure: () => failed++,
      );
      final options = RequestOptions(path: '/test');

      // Normal HTTP 200 response -> server reached.
      interceptor.onResponse(
        Response<dynamic>(requestOptions: options, statusCode: 200),
        ResponseInterceptorHandler(),
      );
      expect(reached, 1);
      expect(failed, 0);

      // HTTP 404 error response -> server WAS reached, NOT an offline failure!
      interceptor.onError(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(requestOptions: options, statusCode: 404),
        ),
        _SwallowErrorHandler(),
      );
      expect(reached, 2);
      expect(failed, 0);

      // Cancelled request -> neither offline nor server reached.
      interceptor.onError(
        DioException(requestOptions: options, type: DioExceptionType.cancel),
        _SwallowErrorHandler(),
      );
      expect(reached, 2);
      expect(failed, 0);

      // Connection error with null response -> transport failure!
      interceptor.onError(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
        _SwallowErrorHandler(),
      );
      expect(reached, 2);
      expect(failed, 1);
    });
  });
}

class _SwallowErrorHandler extends ErrorInterceptorHandler {
  @override
  void next(DioException err) {}
}
