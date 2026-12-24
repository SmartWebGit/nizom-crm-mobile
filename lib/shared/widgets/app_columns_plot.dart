import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_painter.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_scale.dart';

/// The drawing of an `AppColumnsChart`: the figures of the scale, the columns, and the names of the
/// first, the middle and the last one under them. A tap or a finger led along it tells which
/// column is meant ([onPick]).
class AppColumnsPlot extends StatelessWidget {
  const AppColumnsPlot({
    super.key,
    required this.columns,
    required this.names,
    required this.fills,
    required this.scale,
    required this.picked,
    required this.onPick,
    required this.formatMark,
  });

  /// Column → its figures, one per colour of [fills].
  final List<List<num>> columns;

  /// The short name of each column.
  final List<String> names;
  final List<Color> fills;
  final AppColumnsScale scale;
  final int? picked;

  /// The column under the finger; `null` lets the picked one go.
  final ValueChanged<int?> onPick;
  final String Function(num value) formatMark;

  static const double _height = 132;

  /// Two sides of the line need more room to tell the days apart.
  static const double _mirroredHeight = 168;

  int _columnAt(double x, double width) =>
      (x / width * columns.length).floor().clamp(0, columns.length - 1);

  /// The first, the middle and the last column by name; the others by a tap.
  List<String> get _shownNames => [
    if (names.isNotEmpty) names.first,
    if (names.length > 2) names[(names.length - 1) ~/ 2],
    if (names.length > 1) names.last,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final height = scale.mirrored ? _mirroredHeight : _height;
    // The figures of the scale stand level with its lines, so the plot is inset by half a line.
    final label =
        MediaQuery.textScalerOf(context).scale(muted?.fontSize ?? 0) *
        (muted?.height ?? 1);
    final marks = scale.marks;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, mark) in marks.indexed) ...[
              if (i > 0)
                SizedBox(
                  height: math.max(
                    0,
                    (mark.at - marks[i - 1].at) * height - label,
                  ),
                ),
              Text(formatMark(mark.value), style: muted),
            ],
          ],
        ),
        const SizedBox(width: AppSpacing.s1h),
        Expanded(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: label / 2),
                child: LayoutBuilder(
                  builder: (context, box) {
                    int at(Offset point) => _columnAt(point.dx, box.maxWidth);
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTapUp: (details) {
                        final column = at(details.localPosition);
                        onPick(column == picked ? null : column);
                      },
                      onHorizontalDragStart: (details) =>
                          onPick(at(details.localPosition)),
                      onHorizontalDragUpdate: (details) =>
                          onPick(at(details.localPosition)),
                      child: CustomPaint(
                        size: Size(box.maxWidth, height),
                        painter: AppColumnsPainter(
                          columns: columns,
                          fills: fills,
                          scale: scale,
                          picked: picked,
                          gridColor: context.appColors.border,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.s1),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final name in _shownNames)
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
