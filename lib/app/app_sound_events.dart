import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_provider.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';

/// The sounds of the app's own events, not of a widget (DESIGN.md, "Движение, вибро и звук"): the
/// network goes and comes back, the person signs in and out. Only a change is heard: the first
/// answer at start-up (the network, a saved session) is silent. Call it from the app's `build`.
///
/// A weak network flaps (gone and back within a second): the network sounds wait [_networkSettle]
/// for it to stand still, so a blip makes no "lost" / "back" pair, and "back" is heard only after a
/// "lost" that was heard.
void listenSoundEvents(WidgetRef ref) {
  ref.watch(_soundEventsProvider);
}

/// How long the network must keep its state before it is told to the person.
const Duration _networkSettle = Duration(seconds: 2);

/// Owns the pending settle timer and state per [ProviderContainer], cancelling the timer as soon as
/// the listening widget unmounts or the container is disposed.
final _soundEventsProvider = Provider.autoDispose<void>((ref) {
  Timer? networkTimer;
  var toldOffline = false;
  var disposed = false;
  // Distinguishes launching already offline (silent) from losing connection at runtime.
  final initialOnline = ref.read(isOnlineProvider);
  var wasEverOnline = initialOnline.hasValue && initialOnline.value == true;

  void cancelTimer() {
    networkTimer?.cancel();
    networkTimer = null;
  }

  ref.onDispose(() {
    disposed = true;
    cancelTimer();
  });

  void scheduleNetworkSound({required bool now}) {
    cancelTimer();
    networkTimer = Timer(_networkSettle, () {
      networkTimer = null;
      if (disposed) return;
      // Wi-Fi without internet: the blocking modal is still up, so "back" would be a lie.
      if (now && ref.read(networkGateProvider).isBlocked) return;
      // "Lost" twice, or "back" with no "lost" before it, says nothing new.
      final nothingNew = now ? !toldOffline : toldOffline;
      if (nothingNew) return;
      toldOffline = !now;
      AppSounds.play(now ? AppSound.online : AppSound.offline);
    });
  }

  ref
    ..listen<AsyncValue<bool>>(isOnlineProvider, (previous, next) {
      final now = next.value;
      if (now == true) wasEverOnline = true;
      final was = previous?.value;
      if (was == null || now == null || was == now) return;
      scheduleNetworkSound(now: now);
    })
    ..listen<NetworkGateState>(networkGateProvider, (previous, next) {
      if (previous == null || previous.isBlocked == next.isBlocked) return;
      if (next.isBlocked) {
        // After the app has been online, the gate only blocks after its own 2s settle + probe:
        // announce "offline" right away so a brief Wi-Fi flap during the probe cannot cancel it.
        if (!wasEverOnline) return;
        cancelTimer();
        if (!toldOffline) {
          toldOffline = true;
          AppSounds.play(AppSound.offline);
        }
        return;
      }
      // Wi-Fi returned without internet, then real internet returned later: schedule "online" with
      // the usual settle delay so a drop within 2s stays silent.
      if (toldOffline) {
        scheduleNetworkSound(now: true);
      }
    })
    ..listen<AsyncValue<AuthSession?>>(authControllerProvider, _onSession);
});

/// Kept for tests that call it in setUp/tearDown; state is now scoped to each [ProviderContainer].
@visibleForTesting
void resetNetworkSounds() {}

void _onSession(
  AsyncValue<AuthSession?>? previous,
  AsyncValue<AuthSession?> next,
) {
  // Start-up reads the saved tokens: not an event of the person.
  if (previous == null || previous.isLoading || next.isLoading) return;
  final wasIn = previous.value != null;
  final isIn = next.value != null;
  if (wasIn == isIn) return;
  AppSounds.play(isIn ? AppSound.welcome : AppSound.removed);
}
