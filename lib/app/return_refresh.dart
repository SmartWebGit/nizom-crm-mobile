/// Tells whether the app was away long enough for what is on screen to be worth asking again: a
/// permission window or a quick look at a call is not.
class ReturnRefresh {
  ReturnRefresh({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const away = Duration(minutes: 1);

  final DateTime Function() _now;
  DateTime? _leftAt;

  /// The app went out of sight.
  void left() => _leftAt = _now();

  /// The app is back: `true` once, after [away] or more. Without a network nothing is stale: a
  /// failed re-read would put an error in place of what the person still sees.
  bool takeStale({bool online = true}) {
    if (!online) return false;
    final leftAt = _leftAt;
    _leftAt = null;
    return leftAt != null && _now().difference(leftAt) >= away;
  }
}
