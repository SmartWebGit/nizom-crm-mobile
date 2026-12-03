import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';

/// The sheet: title and a month calendar. Tapping a day returns it at once; closing the sheet any
/// other way keeps the old value.
class AppCalendarSheet extends StatelessWidget {
  const AppCalendarSheet({
    super.key,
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
