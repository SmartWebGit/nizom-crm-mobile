/// Which way the last switch of bottom-bar sections went, so the new tab slides in from that side.
///
/// `AppShell` sets it right before it opens another section; `tabPage` reads it while the switch
/// animates. It is only a hint for the motion, not state of the app: nothing else depends on it.
abstract final class TabDirection {
  /// +1: the new section is further along the bar (to the right in LTR), -1: it is behind.
  static int value = 1;

  /// Remembers the direction from section [from] to section [to].
  static void between(int from, int to) => value = to >= from ? 1 : -1;
}
