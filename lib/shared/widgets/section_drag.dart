import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_position.dart';

/// A horizontal swipe anywhere on [child] drags the sections of the bottom bar, one to one with the
/// finger (DESIGN.md, "Нижнее меню"). Past [commitShare] of the width the finger feels a tick:
/// letting go there opens that section, letting go earlier glides back. A quick flick opens it too.
/// Toward a section that does not exist the content only gives a little, like rubber. A finger put
/// down while the sections are still gliding takes them from where they are.
///
/// Scrollable rows inside [child] (tabs, KPI cards, the journal table) keep their own swipe: they
/// sit deeper and win the gesture. With [enabled] off the swipe is not caught at all (inner
/// screens, where a horizontal swipe means "back").
class SectionDrag extends StatefulWidget {
  const SectionDrag({
    super.key,
    required this.position,
    required this.selected,
    required this.count,
    required this.onOpen,
    required this.child,
    this.enabled = true,
  });

  final SectionPosition position;

  /// The section on screen and how many there are.
  final int selected;
  final int count;

  /// The finger let go toward [index], moving at `velocity` sections per second.
  final void Function(int index, double velocity) onOpen;
  final Widget child;
  final bool enabled;

  /// Share of the width the finger has to travel to switch the section.
  static const double commitShare = 0.25;

  /// A flick faster than this (dp/s) switches the section at any distance.
  static const double commitVelocity = 600;

  /// Toward a missing section the drag counts only this much.
  static const double edgeResistance = 0.2;

  @override
  State<SectionDrag> createState() => _SectionDragState();
}

class _SectionDragState extends State<SectionDrag> {
  /// Where the finger has pulled the sections, before [SectionDrag.edgeResistance].
  double _pulled = 0;

  /// Past [SectionDrag.commitShare] toward a section that exists (and has ticked).
  bool _armed = false;

  /// How far (dp) the finger has come, to tell a drag from a tap that trembled.
  double _travelled = 0;

  /// The finger is dragging. A tap or a vertical scroll also "cancels" a swipe that never began.
  bool _dragging = false;

  /// A finger moving by +dx travels `dx * _sign` toward the next section.
  double get _sign => Directionality.of(context) == TextDirection.rtl ? 1 : -1;

  double get _width {
    final width = context.size?.width ?? 0;
    return width > 0 ? width : 1;
  }

  double get _share => _pulled - widget.selected;

  bool _exists(int index) => index >= 0 && index < widget.count;

  /// Nothing moves yet: over a section that is still gliding in, a plain tap begins a drag too.
  void _start(DragStartDetails details) {
    _pulled = widget.position.value;
    _travelled = 0;
    _armed = false;
    _dragging = false;
  }

  @override
  void didUpdateWidget(SectionDrag oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Switched off under the finger: the gesture will not say that it ended.
    if (!widget.enabled && _dragging) {
      // After the frame: moving rebuilds the bar, which is not allowed while building.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _cancel();
      });
    }
  }

  void _cancel() {
    if (_dragging) _back(0);
  }

  void _update(DragUpdateDetails details) {
    if (!_dragging) {
      // The finger takes over from wherever the glide is now.
      _dragging = true;
      widget.position.hold();
      _pulled = widget.position.value;
    }
    _travelled += details.primaryDelta ?? 0;
    _pulled += (details.primaryDelta ?? 0) * _sign / _width;
    // One section at a time, as pages of a book.
    _pulled = _pulled.clamp(widget.selected - 1.0, widget.selected + 1.0);
    final toward = widget.selected + _share.sign.toInt();
    final armed = _share.abs() >= SectionDrag.commitShare && _exists(toward);
    if (armed && !_armed) AppHaptics.tick();
    _armed = armed;
    if (AppMotion.reduced(context)) return;
    widget.position.dragTo(_resisted(_pulled));
  }

  double _resisted(double pulled) {
    final last = widget.count - 1.0;
    if (pulled < 0) return pulled * SectionDrag.edgeResistance;
    if (pulled > last) {
      return last + (pulled - last) * SectionDrag.edgeResistance;
    }
    return pulled;
  }

  void _end(DragEndDetails details) {
    if (!_dragging) return;
    final speed = (details.primaryVelocity ?? 0) * _sign;
    // A tap that trembled while the sections were gliding: they go on where they were going.
    final tap =
        _travelled.abs() < kTouchSlop &&
        speed.abs() < SectionDrag.commitVelocity;
    if (tap) return _back(0);
    final target = _targetFor(speed);
    if (target == widget.selected) return _back(speed / _width);
    if (!_armed) AppHaptics.tick();
    _armed = false;
    _dragging = false;
    widget.onOpen(target, speed / _width);
    AppSounds.play(AppSound.tap);
  }

  /// The section to land on when the finger lets go at [speed] (dp/s).
  int _targetFor(double speed) {
    final int target;
    if (speed.abs() >= SectionDrag.commitVelocity) {
      // The next section in the direction of the flick; a flick back cancels a pulled drag.
      target = speed > 0 ? _pulled.floor() + 1 : _pulled.ceil() - 1;
    } else if (_share.abs() >= SectionDrag.commitShare) {
      target = widget.selected + _share.sign.toInt();
    } else {
      target = widget.selected;
    }
    return target
        .clamp(widget.selected - 1, widget.selected + 1)
        .clamp(0, widget.count - 1);
  }

  void _back(double velocity) {
    _armed = false;
    _dragging = false;
    widget.position.glideTo(
      widget.selected,
      velocity: velocity,
      instant: AppMotion.reduced(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    // The tree keeps one shape whether enabled or not, so the child (the navigator) keeps its state.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: enabled ? _start : null,
      onHorizontalDragUpdate: enabled ? _update : null,
      onHorizontalDragEnd: enabled ? _end : null,
      onHorizontalDragCancel: enabled ? _cancel : null,
      child: widget.child,
    );
  }
}
