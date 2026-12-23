import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_day_cell.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_weekday_label.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_slide_switcher.dart';

/// A mark of a day in the calendar: a few letters under its number (a mentor's initials) and the
/// words a screen reader says for them.
typedef AppCalendarMark = ({String text, String label});

/// The days of one [month] of `AppMonthCalendar`: the weekday names, then always six rows of day
/// keys (empty cells around the month), so the calendar keeps its height from month to month. A
/// new month slides in from the side it comes from; the weekday names stay.
class AppCalendarDaysView extends StatelessWidget {
  const AppCalendarDaysView({
    super.key,
    required this.month,
    required this.isEnabled,
    required this.isSelected,
    required this.onPicked,
    this.isInRange,
    this.markOf,
  });

  /// The first day of the month on screen.
  final DateTime month;
  final bool Function(DateTime day) isEnabled;
  final bool Function(DateTime day) isSelected;
  final ValueChanged<DateTime> onPicked;

  /// For a range: whether [day] lies between its two ends.
  final bool Function(DateTime day)? isInRange;

  /// A short mark under the number of [day] and how a screen reader says it; `null`: none.
  final AppCalendarMark? Function(DateTime day)? markOf;

  /// Gap around each day key (2 on every side: 4 between keys).
  static const double _gap = AppSpacing.s1 / 2;

  /// One row of keys with the gaps around them.
  static const double rowHeight =
      AppCalendarDayCell.keyHeight + AppSizes.edgeTile + 2 * _gap;

  /// The row of weekday names (room for a big system font).
  static const double _weekdaysHeight = AppSpacing.s5;

  /// The whole view: the weekday names and six rows. The other views of the calendar take the same.
  static const double height = _weekdaysHeight + AppSpacing.s1 + 6 * rowHeight;

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final firstDay = material.firstDayOfWeekIndex;
    final now = dushanbeNow();

    return Column(
      children: [
        SizedBox(
          height: _weekdaysHeight,
          child: Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(
                  child: AppCalendarWeekdayLabel(
                    // narrowWeekdays starts on Sunday; the first column is the locale's first day.
                    text: material.narrowWeekdays[(firstDay + column) % 7],
                    isSunday: (firstDay + column) % 7 == 0,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s1),
        Expanded(
          child: AppSlideSwitcher<DateTime>(
            value: month,
            clip: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final week in _weeks(firstDay))
                  Row(
                    children: [
                      for (final day in week)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(_gap),
                            child: day == null
                                ? const SizedBox(
                                    height:
                                        AppCalendarDayCell.keyHeight +
                                        AppSizes.edgeTile,
                                  )
                                : _cell(material, now, day),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _cell(MaterialLocalizations material, DateTime now, DateTime day) {
    final mark = markOf?.call(day);
    return AppCalendarDayCell(
      day: day,
      enabled: isEnabled(day),
      selected: isSelected(day),
      inRange: isInRange?.call(day) ?? false,
      today:
          day.year == now.year && day.month == now.month && day.day == now.day,
      caption: mark?.text,
      label: [material.formatFullDate(day), ?mark?.label].join(', '),
      onTap: () => onPicked(day),
    );
  }

  /// Six weeks around the month, each a list of seven cells (`null` = an empty cell).
  List<List<DateTime?>> _weeks(int firstDayOfWeek) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = (month.weekday % 7 - firstDayOfWeek + 7) % 7;
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(month.year, month.month, d),
    ];
    while (cells.length < 6 * 7) {
      cells.add(null);
    }
    return [for (var i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7)];
  }
}
