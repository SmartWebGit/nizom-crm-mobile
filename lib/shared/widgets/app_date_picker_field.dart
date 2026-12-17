import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// Field that picks one calendar day. Shows it as `DD.MM.YYYY`; on tap a calendar slides up from
/// the bottom (thumb-reachable): a tap on the month opens the months and the years, so any day is
/// three taps away, and one tap on a day picks it and closes the sheet. The calendar offers only
/// days from [minDate] to [maxDate]; "Today" under it picks today when it fits.
///
/// [AppDatePickerField.birthday] is the field of a birthday: from a hundred years back to today,
/// and an empty one opens with the years.
///
/// The widget holds no state: the caller keeps [value] and updates it in [onChanged]. With
/// [onCleared] the sheet also offers "Clear date" while a day is picked (an optional date). The
/// picked day is a plain calendar day (no time, no zone), the same thing the API takes as
/// `YYYY-MM-DD`.
///
/// A form that may change the past takes [minDate] from `PastEditRules.minDateFor(value)`: for a
/// role that may not edit the past it is today in Dushanbe (or the current date of an existing past
/// record), for a role that may it is `null`.
class AppDatePickerField extends StatelessWidget {
  const AppDatePickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.onCleared,
    this.minDate,
    this.maxDate,
    this.hint,
    this.errorText,
    this.enabled = true,
  }) : _birthday = false;

  /// A birthday: no later than today, up to a hundred years back; an empty field opens the years,
  /// around a sixteen-year-old.
  const AppDatePickerField.birthday({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.onCleared,
    this.hint,
    this.errorText,
    this.enabled = true,
  }) : minDate = null,
       maxDate = null,
       _birthday = true;

  final String label;

  /// The picked day, or `null` when nothing is picked.
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  /// Empties the field ("Clear date" in the sheet). `null`: the date cannot be cleared.
  final VoidCallback? onCleared;

  /// The earliest day the calendar offers; `null` means a hundred years back from today.
  final DateTime? minDate;

  /// The latest day the calendar offers; `null` means the end of the year after next.
  final DateTime? maxDate;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool _birthday;

  static const int _defaultYearsBack = 100;
  static const int _defaultYearsAhead = 2;

  /// An empty birthday opens the years around this age.
  static const int _birthdayAnchorAge = 16;

  static DateTime _dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  Future<void> _open(BuildContext context) async {
    final today = parseDate(dushanbeToday())!;
    final yearsBack = DateTime(
      today.year - _defaultYearsBack,
      today.month,
      today.day,
    );
    final first = _dayOf(_birthday ? yearsBack : minDate ?? yearsBack);
    var last = _dayOf(
      _birthday
          ? today
          : maxDate ?? DateTime(today.year + _defaultYearsAhead, 12, 31),
    );
    if (last.isBefore(first)) last = first;

    final empty = value == null;
    var initial = _dayOf(
      value ??
          (_birthday
              ? DateTime(today.year - _birthdayAnchorAge, today.month)
              : today),
    );
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;

    final picked = await showAppSheet<SheetChoice<DateTime>>(
      context,
      builder: (_) => AppCalendarSheet(
        title: label,
        initial: initial,
        first: first,
        last: last,
        selected: value,
        startView: _birthday && empty ? AppCalendarView.years : null,
        showToday: !_birthday,
        canClear: onCleared != null && !empty,
      ),
    );
    if (picked == null || !context.mounted) return;
    final day = picked.value;
    if (day == null) {
      onCleared?.call();
    } else {
      onChanged(_dayOf(day));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPickerField(
      label: label,
      icon: LucideIcons.calendar,
      text: value == null ? null : formatDate(value),
      hint: hint,
      errorText: errorText,
      enabled: enabled,
      onTap: () => _open(context),
    );
  }
}
