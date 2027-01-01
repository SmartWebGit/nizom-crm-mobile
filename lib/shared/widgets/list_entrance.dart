import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Marks the moment a list first shows its rows, so the entrance cascade of `FadeSlideIn` plays
/// once. Without it a row scrolled away and back would fly in again. Pass [enabled] `false` when
/// rows are replaced by a filter or search so only the first load cascades.
class ListEntrance extends StatefulWidget {
  const ListEntrance({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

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
  _EntranceClock(this.playing);
  bool playing;
}

class _ListEntranceState extends State<ListEntrance> {
  late final _EntranceClock _clock = _EntranceClock(widget.enabled);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _timer = Timer(AppMotion.listEntrance, () => _clock.playing = false);
    }
  }

  @override
  void didUpdateWidget(ListEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _timer?.cancel();
      _clock.playing = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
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
