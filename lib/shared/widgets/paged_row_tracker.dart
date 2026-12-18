/// Which rows of a list are leaving and which are arriving, for `PagedListView` with an `itemKey`.
///
/// Fed with the rows before and after a change ([track]), it decides which rows closed (they are
/// put back where they were by [rows] until they are [drop]ped) and which were put in the middle
/// of the list ([isArriving]).
class PagedRowTracker<T> {
  /// A change this small is one person's action (a delete, a new row); a bigger one is the list
  /// being replaced and swaps at once.
  static const int maxAnimatedChanges = 3;

  /// Rows that left the list and are closing, in the order they had: the row and the key of the
  /// row that stood above it (`null`: it was the first).
  final Map<Object, ({T item, Object? above})> _leaving = {};

  /// Keys of the rows that were put in and are growing in.
  final Set<Object> _arriving = {};

  bool isLeaving(Object key) => _leaving.containsKey(key);

  bool isArriving(Object key) => _arriving.contains(key);

  /// The row has finished growing in.
  void arrived(Object key) => _arriving.remove(key);

  /// The row has closed; `true` when it was one of the closing rows.
  bool drop(Object key) => _leaving.remove(key) != null;

  /// Forgets every closing and arriving row (the list was replaced).
  void reset() {
    _leaving.clear();
    _arriving.clear();
  }

  /// Compares the rows before and after and decides which ones close and which ones grow.
  void track(Object Function(T) key, List<T> before, List<T> after) {
    final beforeKeys = [for (final item in before) key(item)];
    final afterKeys = [for (final item in after) key(item)];
    final afterSet = afterKeys.toSet();
    final beforeSet = beforeKeys.toSet();
    final kept = afterSet.intersection(beforeSet);
    final gone = [
      for (var i = 0; i < before.length; i++)
        if (!afterSet.contains(beforeKeys[i])) i,
    ];
    // The rows after the last old one are the next page, not new rows.
    final lastKept = afterKeys.lastIndexWhere(kept.contains);
    final fresh = [
      for (var i = 0; i < lastKept; i++)
        if (!beforeSet.contains(afterKeys[i])) afterKeys[i],
    ];
    if (gone.isEmpty && fresh.isEmpty) return;
    if (kept.isEmpty ||
        gone.length > maxAnimatedChanges ||
        fresh.length > maxAnimatedChanges) {
      reset();
      return;
    }
    for (final i in gone) {
      _leaving[beforeKeys[i]] = (
        item: before[i],
        above: i == 0 ? null : beforeKeys[i - 1],
      );
    }
    _arriving.addAll(fresh);
  }

  /// The rows to draw: [items], with the closing rows back where they were.
  List<T> rows(Object Function(T)? key, List<T> items) {
    if (key == null || _leaving.isEmpty) return items;
    final rows = [...items];
    final keys = [for (final item in items) key(item)];
    _leaving.removeWhere((id, _) => keys.contains(id));
    // A closing row goes under the row that stood above it; that one may be a closing row too
    // (two rows in a row were deleted), so repeat until every anchor is on the screen.
    final waiting = [..._leaving.entries];
    while (waiting.isNotEmpty) {
      final placed = waiting.where(
        (entry) =>
            entry.value.above == null || keys.contains(entry.value.above),
      );
      final next = placed.isEmpty ? waiting.first : placed.first;
      waiting.remove(next);
      final above = next.value.above;
      final at = above == null ? 0 : keys.indexOf(above) + 1;
      rows.insert(at, next.value.item);
      keys.insert(at, next.key);
    }
    return rows;
  }
}
