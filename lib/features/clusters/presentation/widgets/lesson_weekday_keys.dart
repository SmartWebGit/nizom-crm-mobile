import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_pick.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toggle_keys.dart';

/// "All such days of the month" under the calendar of lesson dates: one tap on "Mon" picks every
/// Monday of [month] inside [first]..[last], one more drops them. A key is on while all of them are
/// picked (for [mentorId], when a mentor is in hand).
class LessonWeekdayKeys extends StatelessWidget {
  const LessonWeekdayKeys({
    super.key,
    required this.month,
    required this.first,
    required this.last,
    required this.pick,
    required this.mentorId,
    required this.onChanged,
  });

  /// The first day of the month on screen.
  final DateTime month;
  final DateTime first;
  final DateTime last;
  final LessonDatesPick pick;
  final int? mentorId;
  final ValueChanged<LessonDatesPick> onChanged;

  List<DateTime> _daysOf(Weekday weekday) {
    final count = DateTime(month.year, month.month + 1, 0).day;
    return [
      for (var number = 1; number <= count; number++)
        if (DateTime(month.year, month.month, number) case final day
            when day.weekday == weekday.number &&
                !day.isBefore(first) &&
                !day.isAfter(last))
          day,
    ];
  }

  bool _isOn(Weekday weekday) {
    final days = _daysOf(weekday);
    return days.isNotEmpty && days.every((day) => pick.has(day, mentorId));
  }

  void _apply(Set<Weekday> before, Set<Weekday> after) {
    final added = after.difference(before).expand(_daysOf);
    final dropped = before.difference(after).expand(_daysOf);
    onChanged(pick.withAll(added, mentorId).without(dropped));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final on = {
      for (final weekday in Weekday.values)
        if (_isOn(weekday)) weekday,
    };
    return AppLabeledField(
      label: l10n.clustersWholeMonthDays,
      child: AppToggleKeys<Weekday>(
        options: [
          for (final weekday in Weekday.values)
            AppSelectOption(value: weekday, label: weekday.shortLabel(l10n)),
        ],
        value: on,
        onChanged: (after) => _apply(on, after),
      ),
    );
  }
}
