import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_probe.dart';

/// State of the global offline blocking modal ([OfflineGate]).
@immutable
class NetworkGateState {
  const NetworkGateState({
    this.isBlocked = false,
    this.isChecking = false,
    this.checkFailedTick = 0,
  });

  /// `true` while the blocking "No internet connection" modal must cover the app.
  final bool isBlocked;

  /// `true` while a manual "Check connection" probe is in flight.
  final bool isChecking;

  /// Incremented each time a manual [NetworkGateController.retryNow] fails, so the modal can shake.
  final int checkFailedTick;

  NetworkGateState copyWith({
    bool? isBlocked,
    bool? isChecking,
    int? checkFailedTick,
  }) {
    return NetworkGateState(
      isBlocked: isBlocked ?? this.isBlocked,
      isChecking: isChecking ?? this.isChecking,
      checkFailedTick: checkFailedTick ?? this.checkFailedTick,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NetworkGateState &&
          other.isBlocked == isBlocked &&
          other.isChecking == isChecking &&
          other.checkFailedTick == checkFailedTick;

  @override
  int get hashCode => Object.hash(isBlocked, isChecking, checkFailedTick);
}

/// Combines OS connectivity ([isOnlineProvider]) and real HTTP reachability ([networkProbeProvider]
/// + Dio transport signals) into a single flicker-free blocking gate.
class NetworkGateController extends Notifier<NetworkGateState> {
  /// Matches `_networkSettle` in `app_sound_events.dart` so brief Wi-Fi -> LTE handoffs (< 2s)
  /// never flash a blocking modal.
  static const Duration settleDelay = Duration(seconds: 2);

  /// Background re-check cadence while blocked, so the modal dismisses automatically when internet
  /// returns on the router even if the OS Wi-Fi state never changed.
  static const Duration autoProbeInterval = Duration(seconds: 5);

  Timer? _settleTimer;
  Timer? _autoProbeTimer;
  Future<bool>? _activeRetry;
  bool _probing = false;
  bool _disposed = false;

  /// Bumped whenever the server is known to answer, so a probe that started earlier and fails
  /// later (stale) never re-blocks the app.
  int _reachEpoch = 0;

  @override
  NetworkGateState build() {
    _disposed = false;
    _cancelTimers();
    ref.onDispose(() {
      _disposed = true;
      _cancelTimers();
    });

    ref.listen<AsyncValue<bool>>(isOnlineProvider, _onConnectivityChanged);

    final initial = ref.read(isOnlineProvider);
    if (initial.hasValue && initial.value == false) {
      _ensureAutoProbeTimer();
      return const NetworkGateState(isBlocked: true);
    }
    return const NetworkGateState();
  }

  void _onConnectivityChanged(
    AsyncValue<bool>? previous,
    AsyncValue<bool> next,
  ) {
    if (!next.hasValue) return;
    final prevOnline = previous?.hasValue == true ? previous!.value : null;
    final nowOnline = next.value!;

    if (!nowOnline) {
      if (state.isBlocked) return;
      // First answer at startup is already offline: block immediately without waiting 2s.
      if (prevOnline == null) {
        _setBlocked(true);
        return;
      }
      _settleTimer?.cancel();
      _settleTimer = Timer(settleDelay, () {
        _settleTimer = null;
        if (!_disposed) _setBlocked(true);
      });
    } else {
      _settleTimer?.cancel();
      _settleTimer = null;
      if (state.isBlocked) {
        unawaited(_probeAndUnblockIfAlive());
      }
    }
  }

  /// Called by [NetworkGateInterceptor] when any HTTP response arrives from the server.
  void reportServerReached() {
    if (_disposed) return;
    _reachEpoch++;
    _settleTimer?.cancel();
    _settleTimer = null;
    if (state.isBlocked) {
      _setBlocked(false);
    }
  }

  /// Called by [NetworkGateInterceptor] when a request fails to connect with no HTTP response.
  void reportTransportFailure() {
    if (_disposed || state.isBlocked || _probing || _settleTimer != null) {
      return;
    }
    // Wait out a brief Wi-Fi -> LTE handoff: only a failure that lasts is verified and blocks.
    _settleTimer = Timer(settleDelay, () {
      _settleTimer = null;
      if (!_disposed && !state.isBlocked) unawaited(_verifyTransportFailure());
    });
  }

  /// Manual check triggered by the user tapping "Check connection" (or on app resume while blocked).
  Future<bool> retryNow() {
    if (_activeRetry != null) return _activeRetry!;
    final future = _runManualRetry();
    _activeRetry = future;
    future.whenComplete(() {
      if (identical(_activeRetry, future)) _activeRetry = null;
    });
    return future;
  }

  Future<bool> _runManualRetry() async {
    if (_disposed) return false;
    state = state.copyWith(isChecking: true);
    final epoch = _reachEpoch;
    var alive = false;
    try {
      alive = await ref.read(networkProbeProvider)();
    } on Object {
      alive = false;
    }
    if (_disposed) return alive;

    if (alive) {
      _reachEpoch++;
      _cancelTimers();
      state = state.copyWith(isBlocked: false, isChecking: false);
      return true;
    }

    // The server answered while this probe was in flight: the failed probe is stale.
    if (epoch != _reachEpoch || !state.isBlocked) {
      state = state.copyWith(isChecking: false);
      return true;
    }

    state = state.copyWith(
      isBlocked: true,
      isChecking: false,
      checkFailedTick: state.checkFailedTick + 1,
    );
    _ensureAutoProbeTimer();
    return false;
  }

  Future<void> _verifyTransportFailure() async {
    _probing = true;
    final epoch = _reachEpoch;
    try {
      final alive = await ref.read(networkProbeProvider)();
      if (_disposed) return;
      if (alive) {
        _reachEpoch++;
      } else if (epoch == _reachEpoch) {
        _settleTimer?.cancel();
        _settleTimer = null;
        _setBlocked(true);
      }
    } on Object {
      if (!_disposed && epoch == _reachEpoch) _setBlocked(true);
    } finally {
      _probing = false;
    }
  }

  Future<void> _probeAndUnblockIfAlive() async {
    if (_probing || state.isChecking) return;
    _probing = true;
    try {
      final alive = await ref.read(networkProbeProvider)();
      if (!_disposed && alive) {
        _setBlocked(false);
      }
    } on Object {
      // Keep blocked until next probe succeeds.
    } finally {
      _probing = false;
    }
  }

  void _setBlocked(bool blocked) {
    if (blocked) {
      _ensureAutoProbeTimer();
      if (!state.isBlocked) {
        state = state.copyWith(isBlocked: true);
      }
    } else {
      _cancelTimers();
      if (state.isBlocked || state.isChecking) {
        state = state.copyWith(isBlocked: false, isChecking: false);
      }
    }
  }

  void _ensureAutoProbeTimer() {
    _autoProbeTimer ??= Timer.periodic(autoProbeInterval, (_) {
      if (_disposed || !state.isBlocked || state.isChecking || _probing) return;
      unawaited(_probeAndUnblockIfAlive());
    });
  }

  void _cancelTimers() {
    _settleTimer?.cancel();
    _settleTimer = null;
    _autoProbeTimer?.cancel();
    _autoProbeTimer = null;
  }
}

final networkGateProvider =
    NotifierProvider<NetworkGateController, NetworkGateState>(
      NetworkGateController.new,
    );
