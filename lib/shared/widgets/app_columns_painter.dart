import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

/// Draws the columns of `AppColumnsChart`: hairlines at the top, the middle and the bottom of the
/// scale, and the columns split by series with a small gap between the parts. While one column is
/// picked, the others step back.
class AppColumnsPainter extends CustomPainter {
  const AppColumnsPainter({
    required this.columns,
    required this.fills,
    required this.top,
    required this.picked,
    required this.gridColor,
  });

  /// Column → its figures from the bottom part to the top one.
  final List<List<num>> columns;

  /// One colour per part, in the same order.
  final List<Color> fills;

  /// The figure of the upper line ([scaleTop] of the tallest column).
  final num top;
  final int? picked;
  final Color gridColor;

  static const double _maxBar = 24;
  static const double _gap = 2;

  /// The least height of a part that is not zero: one SMS among hundreds must still be seen.
  static const double _minPart = 2;
  static const _mantissas = [1, 1.2, 1.6, 2, 2.4, 3, 4, 5, 6, 8, 10];

  /// The top of the scale: a round figure not less than [max] with a round half.
  static num scaleTop(num max) {
    if (max <= 0) return 2;
    if (max <= 10) return (max / 2).ceil() * 2;
    final power = math.pow(10, (math.log(max) / math.ln10).floor());
    for (final mantissa in _mantissas) {
      final top = mantissa * power;
      if (top >= max) return top % 1 == 0 ? top.toInt() : top;
    }
    return max;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (columns.isEmpty) return;
    final line = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final share in const [0.0, 0.5, 1.0]) {
      final y = size.height * (1 - share);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }

    final slot = size.width / columns.length;
    final bar = math.min(_maxBar, math.max(2, slot * 0.72)).toDouble();
    for (var i = 0; i < columns.length; i++) {
      final left = slot * i + (slot - bar) / 2;
      _paintColumn(
        canvas,
        columns[i],
        left: left,
        width: bar,
        baseline: size.height,
        unit: size.height / top,
        faded: picked != null && picked != i,
      );
    }
  }

  void _paintColumn(
    Canvas canvas,
    List<num> parts, {
    required double left,
    required double width,
    required double baseline,
    required double unit,
    required bool faded,
  }) {
    final last = parts.lastIndexWhere((value) => value > 0);
    var bottom = baseline;
    for (var i = 0; i <= last; i++) {
      if (parts[i] <= 0) continue;
      final gap = bottom == baseline ? 0.0 : math.min(_gap, width / 2);
      final height = math.max(_minPart, parts[i] * unit - gap);
      bottom -= gap;
      final rect = Rect.fromLTWH(left, bottom - height, width, height);
      final radius = i == last
          ? Radius.circular(math.min(4, math.min(width / 2, height)))
          : Radius.zero;
      canvas.drawRRect(
        RRect.fromRectAndCorners(rect, topLeft: radius, topRight: radius),
        Paint()..color = fills[i].withValues(alpha: faded ? 0.3 : 1),
      );
      bottom -= height;
    }
  }

  @override
  bool shouldRepaint(AppColumnsPainter oldDelegate) =>
      oldDelegate.picked != picked ||
      oldDelegate.top != top ||
      oldDelegate.gridColor != gridColor ||
      !listEquals(oldDelegate.fills, fills) ||
      !_sameColumns(oldDelegate.columns);

  bool _sameColumns(List<List<num>> other) {
    if (other.length != columns.length) return false;
    for (var i = 0; i < columns.length; i++) {
      if (!listEquals(other[i], columns[i])) return false;
    }
    return true;
  }
}
