import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// A range of calendar days: [from] and [to] both included; [to] is `null` for an open end.
typedef AppDateRange = ({DateTime from, DateTime? to});

/// The sheet of a date range: one calendar for both ends. The first tap picks the start, the
/// second the end (a day before the start becomes the new start); a third tap starts over. The
/// days between are soft blue. The line under the title says what the next tap picks.
///
/// "Done" returns the range: one picked day alone is a one-day range, or, with [openEnd], a range
/// without an end. "Clear dates" (with [canClear]) returns `SheetChoice(null)`; closing the sheet
/// any other way returns `null` and keeps the old range.
class AppDateRangeSheet extends StatefulWidget {
  const AppDateRangeSheet({
    super.key,
    required this.title,
    required this.first,
    required this.last,
    this.from,
    this.to,
    this.openEnd = false,
    this.canClear = false,
  });

  final String title;

  /// The earliest and the latest day that can be picked.
  final DateTime first;
  final DateTime last;

  /// The range filled in now, if any.
  final DateTime? from;
  final DateTime? to;

  /// The end may stay empty (a cohort without an end date).
  final bool openEnd;
  final bool canClear;

  @override
  State<AppDateRangeSheet> createState() => _AppDateRangeSheetState();
}

class _AppDateRangeSheetState extends State<AppDateRangeSheet> {
  // An end outside first..last (an old filter) is not offered back.
  late DateTime? _from = _fits(widget.from);
  late DateTime? _to = _from == null ? null : _fits(widget.to);

  DateTime? _fits(DateTime? day) =>
      day == null || day.isBefore(widget.first) || day.isAfter(widget.last)
      ? null
      : day;

  static bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _pick(DateTime day) => setState(() {
    final from = _from;
    if (from == null || _to != null || day.isBefore(from)) {
      _from = day;
      _to = null;
    } else if (widget.openEnd && _same(day, from)) {
      // The start again: no end (a cohort without an end date).
      _to = null;
    } else {
      _to = day;
      AppHaptics.tick();
    }
  });

  bool _isEnd(DateTime day) {
    final from = _from;
    final to = _to;
    return (from != null && _same(day, from)) || (to != null && _same(day, to));
  }

  bool _isBetween(DateTime day) {
    final from = _from;
    final to = _to;
    return from != null && to != null && day.isAfter(from) && day.isBefore(to);
  }

  void _done() {
    final from = _from!;
    Navigator.of(context).pop(
      SheetChoice<AppDateRange>((
        from: from,
        to: _to ?? (widget.openEnd ? null : from),
      )),
    );
  }

  String _status(AppLocalizations l10n) {
    final from = _from;
    final to = _to;
    if (from == null) return l10n.calendarPickStart;
    if (to == null) {
      return widget.openEnd
          ? l10n.calendarPickEndOptional(formatDate(from))
          : l10n.calendarPickEnd(formatDate(from));
    }
    return l10n.calendarRangeDays(
      formatDate(from),
      formatDate(to),
      // Counted on UTC days: a summer-time switch does not lose a day.
      DateTime.utc(
            to.year,
            to.month,
            to.day,
          ).difference(DateTime.utc(from.year, from.month, from.day)).inDays +
          1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = parseDate(dushanbeToday())!;
    var initial = _from ?? _to ?? today;
    if (initial.isBefore(widget.first)) initial = widget.first;
    if (initial.isAfter(widget.last)) initial = widget.last;

    return AppSheetFrame(
      title: widget.title,
      subtitle: _status(l10n),
      gap: AppSpacing.s3,
      footer: Row(
        children: [
          if (widget.canClear) ...[
            Expanded(
              child: AppButton(
                label: l10n.calendarClearDates,
                icon: LucideIcons.eraser,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                onPressed: () =>
                    Navigator.of(context)
                        .pop(const SheetChoice<AppDateRange>(null)),
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
          ],
          Expanded(
            child: AppButton(
              label: l10n.done,
              icon: LucideIcons.check,
              size: AppButtonSize.medium,
              onPressed: _from == null ? null : _done,
            ),
          ),
        ],
      ),
      child: AppMonthCalendar(
        initial: initial,
        first: widget.first,
        last: widget.last,
        isSelected: _isEnd,
        isInRange: _isBetween,
        onPicked: _pick,
      ),
    );
  }
}
