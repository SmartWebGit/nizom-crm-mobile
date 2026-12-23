import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_painter.dart';

/// One series of an [AppColumnsChart]: what it counts and its tone.
typedef ColumnsSeries = ({String label, AppTone tone});

/// One column of an [AppColumnsChart]: a day or a month. [mark] is the short name under the axis,
/// [title] the full one, shown while the column is picked; [values] has one figure per series.
typedef ColumnsEntry = ({String mark, String title, List<num> values});

/// Columns over time, each split by series (the web's stacked bar chart): how much each day had and
/// what it was made of. The heading and the legend hold the figures: of the whole period at first,
/// of one column after a tap or while a finger is led along the chart; a tap on the picked column
/// lets it go. A screen reader steps through the columns like through a slider.
///
/// A series without a single figure is left out. The tones are the app's status tones, so the
/// chart is for states (sent, failed), or for one series.
class AppColumnsChart extends StatefulWidget {
  const AppColumnsChart({
    super.key,
    required this.series,
    required this.entries,
    required this.totalTitle,
    this.formatValue = _plain,
  });

  /// From the bottom of a column to its top.
  final List<ColumnsSeries> series;
  final List<ColumnsEntry> entries;

  /// The heading while no column is picked ("За период").
  final String totalTitle;
  final String Function(num value) formatValue;

  static const double plotHeight = 132;

  static String _plain(num value) => '$value';

  @override
  State<AppColumnsChart> createState() => _AppColumnsChartState();
}

class _AppColumnsChartState extends State<AppColumnsChart> {
  int? _picked;

  @override
  void didUpdateWidget(AppColumnsChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another period: the picked column is a different day now.
    if (oldWidget.entries.length != widget.entries.length) _picked = null;
  }

  void _pick(int? index) {
    if (index == _picked) return;
    AppHaptics.tick();
    setState(() => _picked = index);
  }

  int _columnAt(double x, double width) => (x / width * widget.entries.length)
      .floor()
      .clamp(0, widget.entries.length - 1);

  static num _height(ColumnsEntry entry) =>
      entry.values.fold<num>(0, (sum, value) => sum + value);

  num _sum(int series) =>
      widget.entries.fold<num>(0, (sum, entry) => sum + entry.values[series]);

  /// The figures of one column, or of the whole period (`null`), for the [shown] series.
  ({String title, String total, List<String> parts}) _figures(
    int? column,
    List<int> shown,
  ) {
    num value(int series) =>
        column == null ? _sum(series) : widget.entries[column].values[series];
    return (
      title: column == null ? widget.totalTitle : widget.entries[column].title,
      total: widget.formatValue(
        shown.fold<num>(0, (sum, series) => sum + value(series)),
      ),
      parts: [
        for (final series in shown)
          '${widget.series[series].label} ${widget.formatValue(value(series))}',
      ],
    );
  }

  /// The column a screen reader steps to; from nothing picked, the first or the last one.
  int _next(int by) {
    final last = widget.entries.length - 1;
    final picked = _picked;
    if (picked == null) return by > 0 ? 0 : last;
    return (picked + by).clamp(0, last);
  }

  String _spoken(int? column, List<int> shown) {
    final figures = _figures(column, shown);
    return ['${figures.title}: ${figures.total}', ...figures.parts].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries;
    if (entries.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = context.appColors;
    final shown = [
      for (var i = 0; i < widget.series.length; i++)
        if (_sum(i) > 0) i,
    ];
    final picked = _picked;
    final (:title, :total, :parts) = _figures(picked, shown);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final top = AppColumnsPainter.scaleTop(
      entries.map(_height).reduce((a, b) => a > b ? a : b),
    );
    final half = top / 2 % 1 == 0 ? top ~/ 2 : top / 2;
    // The figures of the scale stand level with its lines, so the plot is inset by half a line.
    final label =
        MediaQuery.textScalerOf(context).scale(muted?.fontSize ?? 0) *
        (muted?.height ?? 1);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Semantics(
        container: true,
        slider: true,
        // The value says all the figures: the texts inside would only repeat them.
        excludeSemantics: true,
        value: _spoken(picked, shown),
        increasedValue: _spoken(_next(1), shown),
        decreasedValue: _spoken(_next(-1), shown),
        onIncrease: () => _pick(_next(1)),
        onDecrease: () => _pick(_next(-1)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: theme.textTheme.bodyMedium)),
                const SizedBox(width: AppSpacing.s2),
                Text(total, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.s1),
            Wrap(
              spacing: AppSpacing.s3,
              runSpacing: AppSpacing.s1,
              children: [
                for (final (row, i) in shown.indexed)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: AppSpacing.s2,
                        height: AppSpacing.s2,
                        decoration: BoxDecoration(
                          color: colors.fill(widget.series[i].tone),
                          borderRadius: AppRadius.smBorder,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s1),
                      Flexible(child: Text(parts[row], style: muted)),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: AppColumnsChart.plotHeight + label,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final value in [top, half, 0])
                        Text(widget.formatValue(value), style: muted),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s1h),
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: label / 2),
                        child: LayoutBuilder(
                          builder: (context, box) => GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            onTapUp: (details) {
                              final column = _columnAt(
                                details.localPosition.dx,
                                box.maxWidth,
                              );
                              _pick(column == picked ? null : column);
                            },
                            onHorizontalDragStart: (details) => _pick(
                              _columnAt(details.localPosition.dx, box.maxWidth),
                            ),
                            onHorizontalDragUpdate: (details) => _pick(
                              _columnAt(details.localPosition.dx, box.maxWidth),
                            ),
                            child: CustomPaint(
                              size: Size(
                                box.maxWidth,
                                AppColumnsChart.plotHeight,
                              ),
                              painter: AppColumnsPainter(
                                columns: [
                                  for (final entry in entries)
                                    [for (final i in shown) entry.values[i]],
                                ],
                                fills: [
                                  for (final i in shown)
                                    colors.fill(widget.series[i].tone),
                                ],
                                top: top,
                                picked: picked,
                                gridColor: colors.border,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final mark in _marks(entries))
                            Flexible(
                              child: Text(
                                mark,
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
            ),
          ],
        ),
      ),
    );
  }

  /// The first, the middle and the last column by name; the others by a tap.
  static List<String> _marks(List<ColumnsEntry> entries) => [
    if (entries.isNotEmpty) entries.first.mark,
    if (entries.length > 2) entries[(entries.length - 1) ~/ 2].mark,
    if (entries.length > 1) entries.last.mark,
  ];
}
