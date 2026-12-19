import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which rows of a list the person has ticked ("Select", then "Move · N"). `null` = the list is
/// not in selection mode; a set (empty or not) = it is. One notifier per list, made as a family
/// provider by the feature that owns the list; [listId] tells the lists of one family apart.
class IdSelection extends Notifier<Set<int>?> {
  IdSelection(this.listId);

  final int listId;

  @override
  Set<int>? build() => null;

  bool get active => state != null;

  /// Enters selection mode with nothing ticked.
  void start() => state = <int>{};

  /// Leaves selection mode and forgets the ticks.
  void stop() => state = null;

  /// Ticks or unticks [id]; does nothing outside selection mode.
  void toggle(int id) {
    final current = state;
    if (current == null) return;
    state = current.contains(id)
        ? ({...current}..remove(id))
        : {...current, id};
  }

  /// Ticks exactly [ids] (the "Select all" button).
  void setAll(Iterable<int> ids) {
    if (state != null) state = {...ids};
  }
}
