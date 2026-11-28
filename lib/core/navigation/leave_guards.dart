import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Asks the person whether unsaved work may be dropped; `true` means "go".
typedef LeaveGuard = Future<bool> Function();

/// The questions of the screens that hold unsaved work. The bottom bar stays on inner screens, and
/// switching its section does not go through `PopScope`, so the shell asks here first. A screen
/// registers with `LeaveGuardScope`.
class LeaveGuards {
  final List<LeaveGuard> _guards = [];

  void add(LeaveGuard guard) => _guards.add(guard);

  void remove(LeaveGuard guard) => _guards.remove(guard);

  /// `false` as soon as one screen wants to stay.
  Future<bool> canLeave() async {
    for (final guard in _guards.reversed.toList()) {
      if (!await guard()) return false;
    }
    return true;
  }
}

final leaveGuardsProvider = Provider<LeaveGuards>((ref) => LeaveGuards());
