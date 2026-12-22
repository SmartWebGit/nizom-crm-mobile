import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_year_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_header.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

enum _Unit { day, month }

/// "‹ [November 2026 ▾] ›": the day or month a report shows. The arrows step one back or forward
/// (a tick and the "step" sound); a tap on the period opens a calendar (a day) or the months and
/// the years (a month), so a far period is two or three taps away. The new period slides in from
/// the side it comes from.
///
/// Without [future] there is no step past today (this month). The earliest period is [first]
/// (by default January 2015, as the date of a cash operation). The widget holds no state: the
/// caller keeps [value] and updates it in [onChanged].
class AppPeriodStepper extends StatelessWidget {
  /// A month; [value] is its first day. [isAllowed] keeps only some months (the journal: months
  /// with lessons): the arrows skip the others, the months sheet fades them.
  const AppPeriodStepper.month({
    super.key,
    required this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.future = false,
    this.isAllowed,
  }) : _unit = _Unit.month;

  /// A day, shown as "Today", "Yesterday" or `DD.MM.YYYY`.
  const AppPeriodStepper.day({
    super.key,
    required this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.future = false,
  }) : isAllowed = null,
       _unit = _Unit.day;

  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  /// The earliest period; `null`: [defaultFirst].
  final DateTime? first;

  /// The latest period; `null`: today (this month), or with [future] the end of the year after
  /// next.
  final DateTime? last;

  /// Periods after today may be picked (a classroom's schedule).
  final bool future;
  final bool Function(DateTime month)? isAllowed;
  final _Unit _unit;

  /// The earliest period by default.
  static final DateTime defaultFirst = DateTime(2015);

  static const int _futureYears = 2;

  bool get _monthly => _unit == _Unit.month;

  DateTime _firstPeriod() => _period(first ?? defaultFirst);

  DateTime _lastPeriod() {
    final last = this.last;
    if (last != null) return _period(last);
    final today = parseDate(dushanbeToday())!;
    return _period(
      future ? DateTime(today.year + _futureYears, 12, 31) : today,
    );
  }

  /// The day, or the first day of the month, of [date].
  DateTime _period(DateTime date) => _monthly
      ? DateTime(date.year, date.month)
      : DateTime(date.year, date.month, date.day);

  bool _allowed(DateTime period) =>
      !_monthly || (isAllowed?.call(period) ?? true);

  /// The nearest period [direction] (-1 back, 1 forward) that may be picked, or `null`.
  DateTime? _step(int direction) {
    final first = _firstPeriod();
    final last = _lastPeriod();
    final from = _period(value);
    for (var k = 1; ; k++) {
      final next = _monthly
          ? DateTime(from.year, from.month + direction * k)
          : DateTime(from.year, from.month, from.day + direction * k);
      if (next.isBefore(first) || next.isAfter(last)) return null;
      if (_allowed(next)) return next;
    }
  }

  void _go(int direction) {
    final next = _step(direction);
    if (next == null) return;
    onChanged(next);
    AppSounds.play(direction > 0 ? AppSound.up : AppSound.down);
  }

  Future<void> _pick(BuildContext context) async {
    final l10n = context.l10n;
    final first = _firstPeriod();
    final lastPeriod = _lastPeriod();
    final current = _period(value);
    final picked = await showAppSheet<SheetChoice<DateTime>>(
      context,
      builder: (_) => _monthly
          ? AppMonthYearSheet(
              title: l10n.calendarPickMonth,
              selected: current,
              first: first,
              last: lastPeriod,
              isAllowed: isAllowed,
            )
          : AppCalendarSheet(
              title: l10n.calendarPickDay,
              initial: current,
              selected: current,
              first: first,
              last: lastPeriod,
              showToday: true,
            ),
    );
    // The screen may be gone by now (back, a role switch): its callback must not run then.
    if (!context.mounted) return;
    final period = picked?.value;
    if (period == null || _period(period) == current) return;
    onChanged(_period(period));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPeriodHeader<DateTime>(
      title: _monthly
          ? formatMonthYear(l10n, value.month, value.year)
          : formatDayGroup(l10n, value),
      titleValue: _period(value),
      titleAction: _monthly ? l10n.calendarChooseMonth : l10n.calendarChooseDay,
      onTitleTap: () => _pick(context),
      onPrevious: _step(-1) == null ? null : () => _go(-1),
      onNext: _step(1) == null ? null : () => _go(1),
      previousTooltip: l10n.periodBack,
      nextTooltip: l10n.periodForward,
    );
  }
}
