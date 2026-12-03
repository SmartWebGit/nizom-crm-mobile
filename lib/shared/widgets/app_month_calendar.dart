import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_day_cell.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_weekday_label.dart';

/// Month calendar for picking one day. Sundays are red, the picked day is a filled circle, today
/// has a ring. Days outside [first]..[last] are shown faded and cannot be tapped.
///
/// One tap on an enabled day calls [onPicked] with that day (no time, no zone). The widget holds
/// only which month is on screen; the caller keeps the picked day.
class AppMonthCalendar extends StatefulWidget {
  const AppMonthCalendar({
    super.key,
    required this.initial,
    required this.first,
    required this.last,
    required this.onPicked,
    this.selected,
  });

  /// Month shown first (its day is not picked by itself).
  final DateTime initial;

  /// The earliest and the latest day that can be picked.
  final DateTime first;
  final DateTime last;

  /// The day that is filled in now, if any.
  final DateTime? selected;
  final ValueChanged<DateTime> onPicked;

  @override
  State<AppMonthCalendar> createState() => _AppMonthCalendarState();
}

class _AppMonthCalendarState extends State<AppMonthCalendar> {
  static const double _cellHeight = 48;

  late DateTime _month = DateTime(widget.initial.year, widget.initial.month);

  DateTime get _firstMonth => DateTime(widget.first.year, widget.first.month);
  DateTime get _lastMonth => DateTime(widget.last.year, widget.last.month);

  bool _isEnabled(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    final first = DateTime(
      widget.first.year,
      widget.first.month,
      widget.first.day,
    );
    final last = DateTime(widget.last.year, widget.last.month, widget.last.day);
    return !d.isBefore(first) && !d.isAfter(last);
  }

  void _shift(int months) {
    setState(() => _month = DateTime(_month.year, _month.month + months));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final canPrev = _month.isAfter(_firstMonth);
    final canNext = _month.isBefore(_lastMonth);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: material.previousMonthTooltip,
              icon: const Icon(LucideIcons.chevronLeft),
              onPressed: canPrev ? () => _shift(-1) : null,
            ),
            Expanded(
              child: Text(
                formatMonthYear(l10n, _month.month, _month.year),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: material.nextMonthTooltip,
              icon: const Icon(LucideIcons.chevronRight),
              onPressed: canNext ? () => _shift(1) : null,
            ),
          ],
        ),
        Row(
          children: [
            for (var column = 0; column < 7; column++)
              Expanded(
                child: AppCalendarWeekdayLabel(
                  // narrowWeekdays starts on Sunday; the first column is the locale's first day.
                  text:
                      material.narrowWeekdays[(material.firstDayOfWeekIndex +
                              column) %
                          7],
                  isSunday: (material.firstDayOfWeekIndex + column) % 7 == 0,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s1),
        for (final week in _weeks(material.firstDayOfWeekIndex))
          Row(
            children: [
              for (final day in week)
                Expanded(
                  child: day == null
                      ? const SizedBox(height: _cellHeight)
                      : AppCalendarDayCell(
                          day: day,
                          enabled: _isEnabled(day),
                          selected:
                              widget.selected != null &&
                              _sameDay(widget.selected!, day),
                          today: _sameDay(dushanbeNow(), day),
                          label: material.formatFullDate(day),
                          onTap: () => widget.onPicked(day),
                        ),
                ),
            ],
          ),
      ],
    );
  }

  /// Weeks of the shown month, each a list of seven cells (`null` = empty cell before the 1st).
  List<List<DateTime?>> _weeks(int firstDayOfWeek) {
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = (_month.weekday % 7 - firstDayOfWeek + 7) % 7;
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(_month.year, _month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return [for (var i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7)];
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
