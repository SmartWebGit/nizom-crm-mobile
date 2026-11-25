import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Marks the moment a list first shows its rows, so the entrance cascade of `FadeSlideIn` plays
/// once. Without it a row scrolled away and back would be built anew and fly in again, which looks
/// fussy. Rows built after [AppMotion.listEntrance] has passed appear at once.
///
/// `PagedListView` already wraps its rows in it; wrap a hand-made list the same way.
class ListEntrance extends StatefulWidget {
  const ListEntrance({super.key, required this.child});

  final Widget child;

  /// Whether the entrance of the enclosing list is still playing. `true` outside a
  /// [ListEntrance], so a lone `FadeSlideIn` keeps working.
  static bool isPlaying(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_ListEntranceScope>();
    return scope?.clock.playing ?? true;
  }

  @override
  State<ListEntrance> createState() => _ListEntranceState();
}

/// Mutable on purpose: rows read it once when they are built; nothing rebuilds when it flips.
class _EntranceClock {
  bool playing = true;
}

class _ListEntranceState extends State<ListEntrance> {
  final _EntranceClock _clock = _EntranceClock();
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppMotion.listEntrance, () => _clock.playing = false);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ListEntranceScope(clock: _clock, child: widget.child);
  }
}

class _ListEntranceScope extends InheritedWidget {
  const _ListEntranceScope({required this.clock, required super.child});

  final _EntranceClock clock;

  @override
  bool updateShouldNotify(_ListEntranceScope oldWidget) => false;
}
