import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_days_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_key.dart';

/// The years from [first] to [last] of `AppMonthCalendar` as keys, four in a row, scrolled so that
/// [anchor] is in the middle. This year is soft blue, the [selected] one blue; a year with nothing
/// to pick is faded.
class AppCalendarYearsView extends StatefulWidget {
  const AppCalendarYearsView({
    super.key,
    required this.first,
    required this.last,
    required this.anchor,
    required this.isEnabled,
    required this.selected,
    required this.onPicked,
  });

  final int first;
  final int last;

  /// The year to show in the middle at first (the one the calendar was on).
  final int anchor;
  final bool Function(int year) isEnabled;
  final int? selected;
  final ValueChanged<int> onPicked;

  static const int _columns = 4;

  @override
  State<AppCalendarYearsView> createState() => _AppCalendarYearsViewState();
}

class _AppCalendarYearsViewState extends State<AppCalendarYearsView> {
  static const double _rowHeight = AppCalendarDaysView.rowHeight;

  late final ScrollController _controller = ScrollController(
    initialScrollOffset: _anchorOffset(),
  );

  /// Puts the row of [AppCalendarYearsView.anchor] in the middle of the view (as tall as the days
  /// view), within the ends of the list.
  double _anchorOffset() {
    const columns = AppCalendarYearsView._columns;
    final rows = (widget.last - widget.first + columns) ~/ columns;
    final row = (widget.anchor - widget.first) ~/ columns;
    final offset =
        row * _rowHeight - (AppCalendarDaysView.height - _rowHeight) / 2;
    final max = rows * _rowHeight - AppCalendarDaysView.height;
    return offset.clamp(0, max < 0 ? 0 : max).toDouble();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.last - widget.first + 1;
    final thisYear = dushanbeNow().year;

    return GridView.builder(
      controller: _controller,
      padding: EdgeInsets.zero,
      itemCount: count < 0 ? 0 : count,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: AppCalendarYearsView._columns,
        mainAxisExtent: _rowHeight,
      ),
      itemBuilder: (context, index) {
        final year = widget.first + index;
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.s1 / 2),
          child: AppCalendarKey(
            text: '$year',
            semanticLabel: '$year',
            enabled: widget.isEnabled(year),
            selected: year == widget.selected,
            current: year == thisYear,
            onTap: () => widget.onPicked(year),
          ),
        );
      },
    );
  }
}
