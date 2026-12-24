import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_scale.dart';

/// Draws the columns of `AppColumnsChart`: hairlines at the marks of the scale, and the columns
/// split by series with a small gap between the parts; on a mirrored scale the last series hangs
/// under the line of zero ([mirroredSides]). While one column is picked, the others step back.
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
      final foot = Offset(slot * i + (slot - bar) / 2, zero);
      final faded = picked != null && picked != i;
      void side(List<ColumnPart> parts, {bool down = false}) => _paintSide(
        canvas,
        parts,
        foot: foot,
        width: bar,
        unit: unit,
        faded: faded,
        down: down,
      );
      if (scale.mirrored) {
        final (:up, :down) = mirroredSides(columns[i]);
        side(up);
        side(down, down: true);
      } else {
        side([
          for (final (series, value) in columns[i].indexed)
            if (value > 0) (series, value),
        ]);
      }
    }
  }

  /// [parts] one after another from the line of zero, up or [down].
  void _paintSide(
    Canvas canvas,
    List<ColumnPart> parts, {
    required Offset foot,
    required double width,
    required double unit,
    required bool faded,
    required bool down,
  }) {
    // On a mirrored scale the two sides are set apart as the parts are.
    var reach = 0.0;
    for (final (i, (series, value)) in parts.indexed) {
      final gap = i > 0
          ? math.min(_gap, width / 2)
          : scale.mirrored
          ? _gap / 2
          : 0.0;
      final height = math.max(_minPart, value * unit - gap);
      reach += gap;
      final rect = Rect.fromLTWH(
        foot.dx,
        down ? foot.dy + reach : foot.dy - reach - height,
        width,
        height,
      );
      final end = i == parts.length - 1 ? _end(rect) : Radius.zero;
      canvas.drawRRect(
        down
            ? RRect.fromRectAndCorners(rect, bottomLeft: end, bottomRight: end)
            : RRect.fromRectAndCorners(rect, topLeft: end, topRight: end),
        _paint(fills[series], faded: faded),
      );
      reach += height;
    }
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
