import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// Field that picks one calendar day. Shows it as `DD.MM.YYYY`; on tap a month calendar slides up
/// from the bottom (thumb-reachable), and one tap on a day picks it and closes the sheet. The
/// calendar offers only days from [minDate] to [maxDate].
///
/// The widget holds no state: the caller keeps [value] and updates it in [onChanged]. The picked
/// day is a plain calendar day (no time, no zone), the same thing the API takes as `YYYY-MM-DD`.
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
    this.minDate,
    this.maxDate,
    this.hint,
    this.errorText,
    this.enabled = true,
  });

  final String label;

  /// The picked day, or `null` when nothing is picked.
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  /// The earliest day the calendar offers; `null` means two years back from today.
  final DateTime? minDate;

  /// The latest day the calendar offers; `null` means the end of the year after next.
  final DateTime? maxDate;
  final String? hint;
  final String? errorText;
  final bool enabled;

  static const int _defaultYearsBack = 2;
  static const int _defaultYearsAhead = 2;

  static DateTime _dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  Future<void> _open(BuildContext context) async {
    final today = parseDate(dushanbeToday())!;
    final first = _dayOf(minDate ?? DateTime(today.year - _defaultYearsBack));
    var last = _dayOf(
      maxDate ?? DateTime(today.year + _defaultYearsAhead, 12, 31),
    );
    if (last.isBefore(first)) last = first;

    var initial = _dayOf(value ?? today);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;

    final picked = await showAppSheet<DateTime>(
      context,
      builder: (_) => _CalendarSheet(
        title: label,
        initial: initial,
        first: first,
        last: last,
      ),
    );
    if (picked != null) onChanged(_dayOf(picked));
  }

  @override
  Widget build(BuildContext context) {
    return AppPickerField(
      label: label,
      icon: Icons.calendar_today_outlined,
      text: value == null ? null : formatDate(value),
      hint: hint,
      errorText: errorText,
      enabled: enabled,
      onTap: () => _open(context),
    );
  }
}

/// The sheet: title and a month calendar. Tapping a day returns it at once; closing the sheet any
/// other way keeps the old value.
class _CalendarSheet extends StatelessWidget {
  const _CalendarSheet({
    required this.title,
    required this.initial,
    required this.first,
    required this.last,
  });

  final String title;
  final DateTime initial;
  final DateTime first;
  final DateTime last;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          0,
          AppSpacing.screenH,
          AppSpacing.s4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.s2),
            AppMonthCalendar(
              initial: initial,
              first: first,
              last: last,
              selected: initial,
              onPicked: (day) => Navigator.of(context).pop(day),
            ),
          ],
        ),
      ),
    );
  }
}
