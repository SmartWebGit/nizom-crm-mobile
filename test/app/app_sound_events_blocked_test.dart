import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/app/app_sound_events.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_probe.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';

import '../support/record_sounds.dart';

class _Network extends Notifier<bool> {
  _Network([this._initial = true]);

  final bool _initial;

  @override
  bool build() => _initial;

  // ignore: use_setters_to_change_properties, an action of the test.
  void set(bool online) => state = online;
}

final _networkProvider = NotifierProvider<_Network, bool>(_Network.new);

class _NoSession extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

class _Listener extends ConsumerWidget {
  const _Listener();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenSoundEvents(ref);
    return const SizedBox();
  }
}

void main() {
  setUp(resetNetworkSounds);
  tearDown(resetNetworkSounds);

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    required NetworkProbe probe,
    bool initialOnline = true,
  }) async {
    final container = ProviderContainer(
      overrides: [
        _networkProvider.overrideWith(() => _Network(initialOnline)),
        isOnlineProvider.overrideWith(
          (ref) => Stream.value(ref.watch(_networkProvider)),
        ),
        networkProbeProvider.overrideWithValue(probe),
        authControllerProvider.overrideWith(_NoSession.new),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const _Listener()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> pumpUntilUnblocked(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    for (
      var i = 0;
      i < 12 && container.read(networkGateProvider).isBlocked;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
    }
  }

  testWidgets(
    '"online" stays silent while blocked, plays after settle when internet returns, and next "offline" works',
    (tester) async {
      final played = recordSounds();
      var probeAlive = false;
      final container = await pumpApp(tester, probe: () async => probeAlive);

      container.read(_networkProvider.notifier).set(false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline]);
      expect(container.read(networkGateProvider).isBlocked, isTrue);

      // Wi-Fi is back without internet: stays blocked and silent.
      container.read(_networkProvider.notifier).set(true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(container.read(networkGateProvider).isBlocked, isTrue);
      expect(played, [AppSound.offline]);

      // Internet really returns on that same Wi-Fi (5s auto-probe):
      // modal closes, but "online" still waits the 2s settle delay.
      probeAlive = true;
      await pumpUntilUnblocked(tester, container);
      expect(container.read(networkGateProvider).isBlocked, isFalse);
      expect(played, [AppSound.offline]);

      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline, AppSound.online]);

      // A subsequent loss of connection is still announced.
      probeAlive = false;
      container.read(_networkProvider.notifier).set(false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline, AppSound.online, AppSound.offline]);
    },
  );

  testWidgets(
    'plays "offline" and then "online" when Wi-Fi stays on but upstream internet drops and returns',
    (tester) async {
      final played = recordSounds();
      var probeAlive = false;
      final container = await pumpApp(tester, probe: () async => probeAlive);

      // OS still reports online, but Dio fails to reach the server.
      container.read(networkGateProvider.notifier).reportTransportFailure();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(container.read(networkGateProvider).isBlocked, isTrue);
      expect(played, [AppSound.offline]);

      // Upstream internet returns -> auto-probe unblocks -> waits settle before "online".
      probeAlive = true;
      await pumpUntilUnblocked(tester, container);
      expect(container.read(networkGateProvider).isBlocked, isFalse);
      expect(played, [AppSound.offline]);

      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline, AppSound.online]);
    },
  );

  testWidgets(
    'unmounting the listener during the settle delay cancels the timer without throwing',
    (tester) async {
      final played = recordSounds();
      var probeAlive = false;
      final container = await pumpApp(tester, probe: () async => probeAlive);

      container.read(_networkProvider.notifier).set(false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline]);

      // Unblock -> 2s settle timer starts for "online".
      probeAlive = true;
      container.read(_networkProvider.notifier).set(true);
      await tester.pump();
      await tester.pump();
      expect(container.read(networkGateProvider).isBlocked, isFalse);

      // Unmount the listener before 2s elapses: no StateError, no late "online" sound.
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox.shrink(),
        ),
      );
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
      expect(played, [AppSound.offline]);
    },
  );

  testWidgets(
    'starting offline is silent at launch and on first reconnect, then announces later drops',
    (tester) async {
      final played = recordSounds();
      var probeAlive = false;
      final container = await pumpApp(
        tester,
        probe: () async => probeAlive,
        initialOnline: false,
      );

      expect(container.read(networkGateProvider).isBlocked, isTrue);
      await tester.pump(const Duration(seconds: 3));
      expect(played, isEmpty);

      // First reconnect after an offline launch is silent ("back" only answers a heard "lost").
      probeAlive = true;
      container.read(_networkProvider.notifier).set(true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(container.read(networkGateProvider).isBlocked, isFalse);
      expect(played, isEmpty);

      // Subsequent drop and recovery are announced normally.
      probeAlive = false;
      container.read(_networkProvider.notifier).set(false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline]);

      probeAlive = true;
      container.read(_networkProvider.notifier).set(true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline, AppSound.online]);
    },
  );

  testWidgets(
    'a drop within 2s after auto-probe unblocks cancels the pending "online" sound',
    (tester) async {
      final played = recordSounds();
      var probeAlive = false;
      final container = await pumpApp(tester, probe: () async => probeAlive);

      container.read(_networkProvider.notifier).set(false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline]);

      // Wi-Fi comes back without internet, then upstream briefly recovers and drops again < 2s.
      container.read(_networkProvider.notifier).set(true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(container.read(networkGateProvider).isBlocked, isTrue);

      probeAlive = true;
      await pumpUntilUnblocked(tester, container);
      expect(container.read(networkGateProvider).isBlocked, isFalse);

      // Drops again 600ms later: pending "online" must be cancelled.
      await tester.pump(const Duration(milliseconds: 600));
      probeAlive = false;
      container.read(_networkProvider.notifier).set(false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline]);
    },
  );

  testWidgets(
    'plays "offline" even if Wi-Fi briefly dropped while the transport probe was in flight',
    (tester) async {
      final played = recordSounds();
      final probeCompleter = Completer<bool>();
      var useCompleter = true;
      var probeAlive = false;

      final container = await pumpApp(
        tester,
        probe: () {
          if (useCompleter) return probeCompleter.future;
          return Future.value(probeAlive);
        },
      );

      // Transport failure starts a 2s settle, then launches the slow probe.
      container.read(networkGateProvider.notifier).reportTransportFailure();
      await tester.pump(const Duration(seconds: 2));

      // While the probe is in flight, Wi-Fi momentarily drops (isOnline == false).
      container.read(_networkProvider.notifier).set(false);
      await tester.pump();

      // The probe fails and opens the blocking modal while isOnline is momentarily false.
      probeCompleter.complete(false);
      await tester.pump();
      expect(container.read(networkGateProvider).isBlocked, isTrue);

      // Wi-Fi returns < 2s later without internet (would have cancelled an uncompleted timer).
      useCompleter = false;
      container.read(_networkProvider.notifier).set(true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline]);

      // Later internet recovers -> "online" plays once.
      probeAlive = true;
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(played, [AppSound.offline, AppSound.online]);
    },
  );
}
