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
  ref
    ..listen<AsyncValue<bool>>(
      isOnlineProvider,
      (previous, next) => _onNetwork(ref, previous, next),
    )
    ..listen<AsyncValue<AuthSession?>>(authControllerProvider, _onSession);
}

/// How long the network must keep its state before it is told to the person.
const Duration _networkSettle = Duration(seconds: 2);

Timer? _networkTimer;

/// Whether the person was told the network is gone, so that "back" has something to answer.
bool _toldOffline = false;

void _onNetwork(
  WidgetRef ref,
  AsyncValue<bool>? previous,
  AsyncValue<bool> next,
) {
  final was = previous?.value;
  final now = next.value;
  if (was == null || now == null || was == now) return;
  _networkTimer?.cancel();
  _networkTimer = Timer(_networkSettle, () {
    _networkTimer = null;
    // Wi-Fi without internet: the blocking modal is still up, so "back" would be a lie.
    if (now && ref.read(networkGateProvider).isBlocked) return;
    // "Lost" twice, or "back" with no "lost" before it, says nothing new.
    final nothingNew = now ? !_toldOffline : _toldOffline;
    if (nothingNew) return;
    _toldOffline = !now;
    AppSounds.play(now ? AppSound.online : AppSound.offline);
  });
}

/// Forgets a pending network sound and what was told (a test starts clean).
@visibleForTesting
void resetNetworkSounds() {
  _networkTimer?.cancel();
  _networkTimer = null;
  _toldOffline = false;
}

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
