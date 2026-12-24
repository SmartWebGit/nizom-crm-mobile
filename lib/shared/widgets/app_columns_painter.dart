import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_scale.dart';

/// Draws the columns of `AppColumnsChart`: hairlines at the marks of the scale, and the columns
/// split by series with a small gap between the parts; on a mirrored scale the last series hangs
/// under the line of zero. While one column is picked, the others step back.
class AppColumnsPainter extends CustomPainter {
  const AppColumnsPainter({
    required this.columns,
    required this.fills,
    required this.scale,
    required this.picked,
    required this.gridColor,
  });

  /// Column → its figures from the bottom part to the top one; over the line and under it on a
  /// mirrored scale.
  final List<List<num>> columns;

  /// One colour per part, in the same order.
  final List<Color> fills;
  final AppColumnsScale scale;
  final int? picked;
  final Color gridColor;

  static const double _maxBar = 24;
  static const double _gap = 2;

  /// The least height of a part that is not zero: one SMS among hundreds must still be seen.
  static const double _minPart = 2;

  @override
  void paint(Canvas canvas, Size size) {
    if (columns.isEmpty) return;
    final line = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final mark in scale.marks) {
      final y = size.height * mark.at;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }

    final slot = size.width / columns.length;
    final bar = math.min(_maxBar, math.max(2, slot * 0.72)).toDouble();
    final unit = size.height / (scale.top + scale.bottom);
    final zero = size.height * scale.zero;
    for (var i = 0; i < columns.length; i++) {
      final left = slot * i + (slot - bar) / 2;
      final faded = picked != null && picked != i;
      final standing = scale.mirrored ? columns[i].take(1) : columns[i];
      _paintStanding(
        canvas,
        standing.toList(),
        foot: Offset(left, scale.mirrored ? zero - _gap / 2 : zero),
        width: bar,
        unit: unit,
        faded: faded,
      );
      if (scale.mirrored) {
        _paintHanging(
          canvas,
          columns[i].last,
          from: Offset(left, zero + _gap / 2),
          width: bar,
          unit: unit,
          faded: faded,
        );
      }
    }
  }

  void _paintStanding(
    Canvas canvas,
    List<num> parts, {
    required Offset foot,
    required double width,
    required double unit,
    required bool faded,
  }) {
    final last = parts.lastIndexWhere((value) => value > 0);
    var bottom = foot.dy;
    for (var i = 0; i <= last; i++) {
      if (parts[i] <= 0) continue;
      final gap = bottom == foot.dy ? 0.0 : math.min(_gap, width / 2);
      final height = math.max(_minPart, parts[i] * unit - gap);
      bottom -= gap;
      final rect = Rect.fromLTWH(foot.dx, bottom - height, width, height);
      final radius = i == last ? _end(rect) : Radius.zero;
      canvas.drawRRect(
        RRect.fromRectAndCorners(rect, topLeft: radius, topRight: radius),
        _paint(fills[i], faded: faded),
      );
      bottom -= height;
    }
  }

  void _paintHanging(
    Canvas canvas,
    num value, {
    required Offset from,
    required double width,
    required double unit,
    required bool faded,
  }) {
    if (value <= 0) return;
    final height = math.max(_minPart, value * unit - _gap / 2);
    final rect = Rect.fromLTWH(from.dx, from.dy, width, height);
    final radius = _end(rect);
    canvas.drawRRect(
      RRect.fromRectAndCorners(rect, bottomLeft: radius, bottomRight: radius),
      _paint(fills.last, faded: faded),
    );
  }

  /// The rounding of the far end of a column.
  static Radius _end(Rect rect) =>
      Radius.circular(math.min(4, math.min(rect.width / 2, rect.height)));

  static Paint _paint(Color fill, {required bool faded}) =>
      Paint()..color = fill.withValues(alpha: faded ? 0.3 : 1);

  @override
  bool shouldRepaint(AppColumnsPainter oldDelegate) =>
      oldDelegate.picked != picked ||
      oldDelegate.scale != scale ||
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
