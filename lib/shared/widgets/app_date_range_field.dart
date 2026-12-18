import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// Field of a date range «from — to» in one calendar: shows `01.03.2026 — 15.03.2026` (or «from
/// 01.03.2026» / «to 15.03.2026» when one end is empty); a tap opens [AppDateRangeSheet], where the
/// first tap picks the start and the second the end. The calendar has the year and month views of
/// `AppMonthCalendar`, so any range is a few taps away.
///
/// The widget holds no state: the caller keeps [from] and [to] and updates them in [onChanged]. One
/// day alone is a one-day range; with [openEnd] it is a range without an end (`to == null`). With
/// [onCleared] the sheet offers "Clear dates" while a range is filled in. Days are plain calendar
/// days (no time, no zone), as the API takes `YYYY-MM-DD`.
class AppDateRangeField extends StatelessWidget {
  const AppDateRangeField({
    super.key,
    required this.label,
    required this.from,
    required this.to,
    required this.onChanged,
    this.onCleared,
    this.minDate,
    this.maxDate,
    this.openEnd = false,
    this.hint,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final DateTime? from;
  final DateTime? to;

  /// The new range: [from] always, the end `null` only with [openEnd].
  final void Function(DateTime from, DateTime? to) onChanged;

  /// Empties both ends ("Clear dates" in the sheet). `null`: the range cannot be cleared.
  final VoidCallback? onCleared;

  /// The earliest day the calendar offers; `null` means a hundred years back from today.
  final DateTime? minDate;

  /// The latest day the calendar offers; `null` means the end of the year after next.
  final DateTime? maxDate;
  final bool openEnd;
  final String? hint;
  final String? errorText;
  final bool enabled;

  static const int _defaultYearsBack = 100;
  static const int _defaultYearsAhead = 2;

  static DateTime _dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  String? _text(AppLocalizations l10n) {
    final from = this.from;
    final to = this.to;
    if (from != null && to != null) {
      return '${formatDate(from)} — ${formatDate(to)}';
    }
    if (from != null) return l10n.dateRangeFromOnly(formatDate(from));
    if (to != null) return l10n.dateRangeToOnly(formatDate(to));
    return null;
  }

  Future<void> _open(BuildContext context) async {
    final today = parseDate(dushanbeToday())!;
    final first = _dayOf(
      minDate ??
          DateTime(today.year - _defaultYearsBack, today.month, today.day),
    );
    var last = _dayOf(
      maxDate ?? DateTime(today.year + _defaultYearsAhead, 12, 31),
    );
    if (last.isBefore(first)) last = first;
    final empty = from == null && to == null;

    final picked = await showAppSheet<SheetChoice<AppDateRange>>(
      context,
      builder: (_) => AppDateRangeSheet(
        title: label,
        first: first,
        last: last,
        from: from == null ? null : _dayOf(from!),
        to: to == null ? null : _dayOf(to!),
        openEnd: openEnd,
        canClear: onCleared != null && !empty,
      ),
    );
    if (picked == null || !context.mounted) return;
    final range = picked.value;
    if (range == null) {
      onCleared?.call();
    } else {
      onChanged(range.from, range.to);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPickerField(
      label: label,
      icon: LucideIcons.calendarRange,
      text: _text(context.l10n),
      hint: hint,
      errorText: errorText,
      enabled: enabled,
      onTap: () => _open(context),
    );
  }
}
