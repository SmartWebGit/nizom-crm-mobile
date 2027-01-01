import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_plot.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_scale.dart';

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
/// chart is for states (sent, failed), for one series, or for income and expense: then it is
/// [mirrored], what came in stands on the line and what went out hangs under it, by one scale.
class AppColumnsChart extends StatefulWidget {
  const AppColumnsChart({
    super.key,
    required this.series,
    required this.entries,
    required this.totalTitle,
    this.mirrored = false,
    this.total,
    this.formatValue = _plain,
    this.formatMark,
  }) : assert(!mirrored || series.length == 2, 'A mirror has two sides');

  /// From the bottom of a column to its top; over the line and under it when [mirrored].
  final List<ColumnsSeries> series;
  final List<ColumnsEntry> entries;

  /// The heading while no column is picked ("За период").
  final String totalTitle;
  final bool mirrored;

  /// The figure beside the heading from the figures per series, `null` for none; without it, their
  /// sum.
  final String? Function(List<num> values)? total;
  final String Function(num value) formatValue;

  /// The figures of the scale, when they are to be shorter than [formatValue].
  final String Function(num value)? formatMark;

  static String _plain(num value) => '$value';

  @override
  State<AppColumnsChart> createState() => _AppColumnsChartState();
}

class _AppColumnsChartState extends State<AppColumnsChart> {
  int? _picked;

  @override
  void didUpdateWidget(AppColumnsChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another period (even of the same length, e.g. two 30-day months): drop the stale pick.
    final changed =
        oldWidget.entries.length != widget.entries.length ||
        (widget.entries.isNotEmpty &&
            oldWidget.entries.isNotEmpty &&
            (oldWidget.entries.first.title != widget.entries.first.title ||
                oldWidget.entries.last.title != widget.entries.last.title));
    if (changed) _picked = null;
  }

  void _pick(int? index) {
    if (index == _picked) return;
    AppHaptics.tick();
    setState(() => _picked = index);
  }

  /// The figures per series of one column, or of the whole period (`null`).
  List<num> _values(int? column) => column != null
      ? widget.entries[column].values
      : [
          for (var i = 0; i < widget.series.length; i++)
            widget.entries.fold<num>(0, (sum, entry) => sum + entry.values[i]),
        ];

  /// The heading of one column, or of the whole period (`null`), for the [shown] series.
  ({String title, String? total, List<String> parts}) _figures(
    int? column,
    List<int> shown,
  ) {
    final values = _values(column);
    final total = widget.total;
    return (
      title: column == null ? widget.totalTitle : widget.entries[column].title,
      total: total != null
          ? total(values)
          : widget.formatValue(values.fold<num>(0, (sum, v) => sum + v)),
      parts: [
        for (final i in shown)
          '${widget.series[i].label} ${widget.formatValue(values[i])}',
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
    final (:title, :total, :parts) = _figures(column, shown);
    return [total == null ? title : '$title: $total', ...parts].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries;
    if (entries.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = context.appColors;
    final sums = _values(null);
    final shown = [
      for (final (i, sum) in sums.indexed)
        if (widget.mirrored || sum > 0) i,
    ];
    final columns = [
      for (final entry in entries) [for (final i in shown) entry.values[i]],
    ];
    final picked = _picked;
    final (:title, :total, :parts) = _figures(picked, shown);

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
                // An empty text keeps the height: the plot must not jump under the finger.
                Text(total ?? '', style: theme.textTheme.titleMedium),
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
                      Flexible(
                        child: Text(
                          parts[row],
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s3),
            AppColumnsPlot(
              columns: columns,
              names: [for (final entry in entries) entry.mark],
              fills: [
                for (final i in shown) colors.fill(widget.series[i].tone),
              ],
              scale: AppColumnsScale.fit(columns, mirrored: widget.mirrored),
              picked: picked,
              onPick: _pick,
              formatMark: widget.formatMark ?? widget.formatValue,
            ),
          ],
        ),
      ),
    );
  }
}
