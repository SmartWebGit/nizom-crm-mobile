import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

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
              icon: const Icon(Icons.chevron_left),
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
              icon: const Icon(Icons.chevron_right),
              onPressed: canNext ? () => _shift(1) : null,
            ),
          ],
        ),
        Row(
          children: [
            for (var column = 0; column < 7; column++)
              Expanded(
                child: _WeekdayLabel(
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
                      : _DayCell(
                          day: day,
                          enabled: _isEnabled(day),
                          selected:
                              widget.selected != null &&
                              _sameDay(widget.selected!, day),
                          today: _sameDay(DateTime.now(), day),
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

class _WeekdayLabel extends StatelessWidget {
  const _WeekdayLabel({required this.text, required this.isSunday});

  final String text;
  final bool isSunday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExcludeSemantics(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelMedium?.copyWith(
          color: isSunday
              ? context.appColors.errorText
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.enabled,
    required this.selected,
    required this.today,
    required this.label,
    required this.onTap,
  });

  final DateTime day;
  final bool enabled;
  final bool selected;
  final bool today;
  final String label;
  final VoidCallback onTap;

  static const double _circle = 40;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final isSunday = day.weekday == DateTime.sunday;

    final Color foreground;
    if (selected) {
      foreground = scheme.onPrimary;
    } else if (!enabled) {
      foreground = scheme.onSurfaceVariant.withValues(alpha: 0.4);
    } else if (isSunday) {
      foreground = colors.errorText;
    } else {
      foreground = scheme.onSurface;
    }

    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: enabled ? onTap : null,
        customBorder: const CircleBorder(),
        child: Center(
          child: AnimatedContainer(
            duration: AppMotion.resolve(context, AppMotion.fast),
            curve: AppMotion.curve,
            width: _circle,
            height: _circle,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? colors.primaryFill : Colors.transparent,
              border: today && !selected
                  ? Border.all(color: colors.primaryText)
                  : null,
            ),
            child: Text(
              '${day.day}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: foreground,
                fontWeight: selected || today
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
