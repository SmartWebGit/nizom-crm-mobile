import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_days_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_months_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_years_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_header.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_zoom_switcher.dart';

/// What [AppMonthCalendar] shows: the days of a month, the months of a year or the years.
enum AppCalendarView { days, months, years }

/// Calendar for picking a day (or, with [pickMonth], a month) in three taps: a year, a month, a
/// day. The header "‹ November 2026 ▾ ›" steps a month; a tap on the month opens the twelve months
/// of the year ("‹ 2026 ▾ ›" steps a year), a tap on the year opens the years. Picking a year
/// shows its months, picking a month shows its days.
///
/// The keys are those of the tactile kit ([AppCalendarDayCell]): Sundays are red, the picked day is
/// blue, today soft blue; what is outside [first]..[last] is faded and cannot be tapped. A swipe
/// to the side turns the month (or the year); every view has the same height, so the sheet does
/// not jump. Turning ticks and plays "swipe", a picked key plays "select".
///
/// One tap on an enabled day calls [onPicked] with that day (no time, no zone). The widget holds
/// only what is on screen; the caller keeps the picked day (or days, with [isSelected]).
class AppMonthCalendar extends StatefulWidget {
  const AppMonthCalendar({
    super.key,
    required this.initial,
    required this.first,
    required this.last,
    required this.onPicked,
    this.selected,
    this.isSelected,
    this.startView,
    this.pickMonth = false,
    this.isMonthEnabled,
    this.isInRange,
  }) : assert(
         !pickMonth || startView != AppCalendarView.days,
         'A month picker has no days to start with',
       );

  /// Month shown first (its day is not picked by itself).
  final DateTime initial;

  /// The earliest and the latest day that can be picked.
  final DateTime first;
  final DateTime last;

  /// The day (or month) that is filled in now, if any.
  final DateTime? selected;

  /// For picking several days: whether [day] is filled in. When given, it is asked instead of
  /// [selected], and the caller adds or drops the day in [onPicked].
  final bool Function(DateTime day)? isSelected;
  final ValueChanged<DateTime> onPicked;

  /// The view to open with: the days (default), or the years for a birthday. A month picker opens
  /// with the months.
  final AppCalendarView? startView;

  /// Pick a month, not a day: [onPicked] gets the first day of the month.
  final bool pickMonth;

  /// For a month picker: whether a month (its first day) may be picked, on top of the range (the
  /// journal offers only months with lessons).
  final bool Function(DateTime month)? isMonthEnabled;

  /// For a range: whether a day lies between its two ends (the ends are [isSelected]).
  final bool Function(DateTime day)? isInRange;

  @override
  State<AppMonthCalendar> createState() => _AppMonthCalendarState();
}

class _AppMonthCalendarState extends State<AppMonthCalendar> {
  late DateTime _month = _clampMonth(
    DateTime(widget.initial.year, widget.initial.month),
  );
  late AppCalendarView _view =
      widget.startView ??
      (widget.pickMonth ? AppCalendarView.months : AppCalendarView.days);

  /// How far the finger went sideways in the current swipe.
  double _drag = 0;

  /// A swipe this long (or this fast) turns the page.
  static const double _swipeDistance = 48;
  static const double _swipeVelocity = 300;

  DateTime get _firstMonth => DateTime(widget.first.year, widget.first.month);
  DateTime get _lastMonth => DateTime(widget.last.year, widget.last.month);

  DateTime _clampMonth(DateTime month) {
    final first = DateTime(widget.first.year, widget.first.month);
    final last = DateTime(widget.last.year, widget.last.month);
    if (month.isBefore(first)) return first;
    if (month.isAfter(last)) return last;
    return month;
  }

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _isDayEnabled(DateTime day) =>
      !_dayOf(day).isBefore(_dayOf(widget.first)) &&
      !_dayOf(day).isAfter(_dayOf(widget.last));

  bool _isDaySelected(DateTime day) {
    final many = widget.isSelected;
    if (many != null) return many(day);
    final one = widget.selected;
    return one != null &&
        one.year == day.year &&
        one.month == day.month &&
        one.day == day.day;
  }

  bool _isMonthEnabled(DateTime month) =>
      !month.isBefore(_firstMonth) &&
      !month.isAfter(_lastMonth) &&
      (widget.isMonthEnabled?.call(month) ?? true);

  bool _isYearEnabled(int year) {
    if (year < widget.first.year || year > widget.last.year) return false;
    if (widget.isMonthEnabled == null) return true;
    for (var month = 1; month <= 12; month++) {
      if (_isMonthEnabled(DateTime(year, month))) return true;
    }
    return false;
  }

  /// The page [direction] (-1 back, 1 forward) of the view, or `null` past the range.
  DateTime? _pageFrom(int direction) {
    final next = switch (_view) {
      AppCalendarView.days => DateTime(_month.year, _month.month + direction),
      AppCalendarView.months => DateTime(_month.year + direction, _month.month),
      AppCalendarView.years => null,
    };
    if (next == null) return null;
    if (_view == AppCalendarView.months) {
      return _isYearEnabled(next.year) ? _clampMonth(next) : null;
    }
    return next.isBefore(_firstMonth) || next.isAfter(_lastMonth) ? null : next;
  }

  void _turn(int direction) {
    final next = _pageFrom(direction);
    if (next == null) return;
    AppSounds.play(direction > 0 ? AppSound.up : AppSound.down);
    setState(() => _month = next);
  }

  void _onSwipeEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final distance = _drag;
    _drag = 0;
    final towards = velocity.abs() >= _swipeVelocity ? velocity : distance;
    if (velocity.abs() < _swipeVelocity && distance.abs() < _swipeDistance) {
      return;
    }
    // The finger moves left: the next page comes from the right.
    final direction = towards < 0 ? 1 : -1;
    if (_pageFrom(direction) == null) return;
    AppHaptics.tick();
    _turn(direction);
  }

  void _onTitleTap() => setState(() {
    _view = switch (_view) {
      AppCalendarView.days => AppCalendarView.months,
      AppCalendarView.months => AppCalendarView.years,
      AppCalendarView.years => AppCalendarView.months,
    };
  });

  void _pickMonth(DateTime month) {
    if (widget.pickMonth) {
      widget.onPicked(month);
      return;
    }
    setState(() {
      _month = month;
      _view = AppCalendarView.days;
    });
  }

  void _pickYear(int year) => setState(() {
    var month = _clampMonth(DateTime(year, _month.month));
    // A month picker with gaps (the journal): land on a month that can be picked.
    if (!_isMonthEnabled(month)) {
      for (var m = 1; m <= 12; m++) {
        if (_isMonthEnabled(DateTime(year, m))) {
          month = DateTime(year, m);
          break;
        }
      }
    }
    _month = month;
    _view = AppCalendarView.months;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final selected = widget.selected;
    final years = _view == AppCalendarView.years;

    final (
      String title,
      String action,
      String previous,
      String next,
    ) = switch (_view) {
      AppCalendarView.days => (
        formatMonthYear(l10n, _month.month, _month.year),
        l10n.calendarChooseMonthYear,
        material.previousMonthTooltip,
        material.nextMonthTooltip,
      ),
      AppCalendarView.months => (
        '${_month.year}',
        l10n.calendarChooseYear,
        l10n.calendarPreviousYear,
        l10n.calendarNextYear,
      ),
      AppCalendarView.years => (
        l10n.calendarPickYear,
        l10n.calendarChooseMonth,
        l10n.calendarPreviousYear,
        l10n.calendarNextYear,
      ),
    };

    final body = switch (_view) {
      AppCalendarView.days => AppCalendarDaysView(
        month: _month,
        isEnabled: _isDayEnabled,
        isSelected: _isDaySelected,
        isInRange: widget.isInRange,
        onPicked: widget.onPicked,
      ),
      AppCalendarView.months => AppCalendarMonthsView(
        year: _month.year,
        isEnabled: _isMonthEnabled,
        selected: selected == null
            ? null
            : DateTime(selected.year, selected.month),
        onPicked: _pickMonth,
      ),
      AppCalendarView.years => AppCalendarYearsView(
        first: widget.first.year,
        last: widget.last.year,
        anchor: _month.year,
        isEnabled: _isYearEnabled,
        selected: selected?.year,
        onPicked: _pickYear,
      ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppPeriodHeader<num>(
          title: title,
          // Days by month, months by year; the years have no steps.
          titleValue: _view == AppCalendarView.days
              ? _month.year * 12 + _month.month
              : _month.year,
          titleGroup: _view,
          titleAction: action,
          titleIcon: years ? LucideIcons.chevronUp : LucideIcons.chevronDown,
          onTitleTap: _onTitleTap,
          onPrevious: _pageFrom(-1) == null ? null : () => _turn(-1),
          onNext: _pageFrom(1) == null ? null : () => _turn(1),
          previousTooltip: previous,
          nextTooltip: next,
          showArrows: !years,
        ),
        const SizedBox(height: AppSpacing.s3),
        GestureDetector(
          onHorizontalDragStart: years ? null : (_) => _drag = 0,
          onHorizontalDragUpdate: years
              ? null
              : (details) => _drag += details.primaryDelta ?? 0,
          onHorizontalDragEnd: years ? null : _onSwipeEnd,
          child: SizedBox(
            height: AppCalendarDaysView.height,
            child: AppZoomSwitcher(state: _view, child: body),
          ),
        ),
      ],
    );
  }
}
