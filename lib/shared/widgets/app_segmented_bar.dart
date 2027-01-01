import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// One colored slice of an [AppSegmentedBar].
typedef AppBarSegment = ({int value, Color color});

/// A horizontal proportional bar made of colored segments (attendance breakdown in the journal).
///
/// Segment widths glide smoothly on the GPU canvas via [CustomPainter] with [AppMotion.standard]
/// (zero per-frame relayout, interruptible during rapid taps). Under "Remove animations" widths
/// snap immediately.
class AppSegmentedBar extends StatefulWidget {
  const AppSegmentedBar({
    super.key,
    required this.segments,
    required this.emptyColor,
    this.height = AppSpacing.s2h,
    this.borderRadius = AppRadius.smBorder,
  });

  final List<AppBarSegment> segments;
  final Color emptyColor;
  final double height;
  final BorderRadius borderRadius;

  @override
  State<AppSegmentedBar> createState() => _AppSegmentedBarState();
}

class _AppSegmentedBarState extends State<AppSegmentedBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    value: 1,
  );
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.standard,
  );

  late List<double> _from = _sharesOf(widget.segments);
  late List<double> _to = _from;

  static List<double> _sharesOf(List<AppBarSegment> segments) {
    final total = segments.fold<int>(0, (sum, s) => sum + math.max(0, s.value));
    if (total == 0) return List<double>.filled(segments.length, 0);
    return [for (final s in segments) math.max(0, s.value) / total];
  }

  static bool _listEquals(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if ((a[i] - b[i]).abs() > 1e-6) return false;
    }
    return true;
  }

  List<double> _currentShares() {
    final t = _curved.value;
    return [
      for (var i = 0; i < _to.length; i++) _from[i] + (_to[i] - _from[i]) * t,
    ];
  }

  @override
  void didUpdateWidget(AppSegmentedBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _sharesOf(widget.segments);
    if (_listEquals(next, _to)) return;

    if (AppMotion.reduced(context) || next.length != _to.length) {
      _from = next;
      _to = next;
      _controller.value = 1;
      return;
    }

    _from = _currentShares();
    _to = next;
    _controller
      ..duration = AppMotion.base
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = [for (final segment in widget.segments) segment.color];
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: ColoredBox(
            color: widget.emptyColor,
            child: CustomPaint(
              painter: _SegmentedBarPainter(
                animation: _curved,
                from: _from,
                to: _to,
                colors: colors,
                isRtl: isRtl,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentedBarPainter extends CustomPainter {
  _SegmentedBarPainter({
    required this.animation,
    required this.from,
    required this.to,
    required this.colors,
    required this.isRtl,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<double> from;
  final List<double> to;
  final List<Color> colors;
  final bool isRtl;

  final Paint _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = animation.value;
    final shares = <double>[
      for (var i = 0; i < to.length; i++) from[i] + (to[i] - from[i]) * t,
    ];
    final totalShare = shares.fold<double>(0, (sum, share) => sum + share);
    if (totalShare <= 1e-4) return;

    final visible = <int>[
      for (var i = 0; i < shares.length; i++)
        if (shares[i] > 1e-4) i,
    ];
    // Close any subpixel gap only when segments fill the whole track (never on 0 <-> N growth).
    final snapEnd = totalShare >= 0.999;

    var used = 0.0;
    for (var pos = 0; pos < visible.length; pos++) {
      final index = visible[pos];
      final isLast = pos == visible.length - 1;
      final width = isLast && snapEnd
          ? math.max(0.0, size.width - used)
          : (size.width * shares[index]).clamp(0.0, size.width - used);
      if (width > 0) {
        final left = isRtl ? size.width - used - width : used;
        _paint.color = colors[index];
        canvas.drawRect(Rect.fromLTWH(left, 0, width, size.height), _paint);
        used += width;
      }
    }
  }

  @override
  bool shouldRepaint(_SegmentedBarPainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.isRtl != isRtl ||
      !_colorsEqual(oldDelegate.colors, colors);

  static bool _colorsEqual(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
