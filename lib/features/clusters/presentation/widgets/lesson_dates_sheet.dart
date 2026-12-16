import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// The lesson dates of a subgroup in a month calendar: a tap picks a day or drops it, "Done · N"
/// returns the days. Closing the sheet any other way keeps the old ones.
class LessonDatesSheet extends StatefulWidget {
  const LessonDatesSheet({
    super.key,
    required this.initial,
    required this.first,
    required this.last,
  });

  final Set<DateTime> initial;
  final DateTime first;
  final DateTime last;

  /// Opens the sheet; `null` when it was closed without "Done".
  static Future<Set<DateTime>?> show(
    BuildContext context, {
    required Set<DateTime> initial,
    required DateTime first,
    required DateTime last,
  }) => showAppSheet<Set<DateTime>>(
    context,
    builder: (_) =>
        LessonDatesSheet(initial: initial, first: first, last: last),
  );

  @override
  State<LessonDatesSheet> createState() => _LessonDatesSheetState();
}

class _LessonDatesSheetState extends State<LessonDatesSheet> {
  late final _days = {
    for (final day in widget.initial) DateTime(day.year, day.month, day.day),
  };

  /// The month to open on: the first picked day, else the first day allowed.
  DateTime get _start {
    final sorted = _days.toList()..sort();
    final first = sorted.isEmpty ? widget.first : sorted.first;
    return first.isBefore(widget.first) ? widget.first : first;
  }

  late final DateTime _initialMonth = _start;

  void _toggle(DateTime day) => setState(() {
    if (!_days.remove(day)) _days.add(day);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSheetFrame(
      title: l10n.clustersSubgroupDates,
      subtitle: l10n.clustersDatesHint,
      gap: AppSpacing.s3,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppMonthCalendar(
            initial: _initialMonth,
            first: widget.first,
            last: widget.last,
            isSelected: _days.contains,
            onPicked: _toggle,
          ),
          const SizedBox(height: AppSpacing.s4),
          AppButton(
            label: l10n.clustersDatesDone(_days.length),
            onPressed: () => Navigator.of(context).pop(Set.of(_days)),
          ),
        ],
      ),
    );
  }
}
