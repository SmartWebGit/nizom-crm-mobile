import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// The sheet: the standard header (title and "×") and a month calendar. Tapping a day returns it
/// at once; closing the sheet any other way keeps the old value.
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
    return AppSheetFrame(
      title: title,
      gap: AppSpacing.s3,
      child: AppMonthCalendar(
        initial: initial,
        first: first,
        last: last,
        selected: initial,
        onPicked: (day) => Navigator.of(context).pop(day),
      ),
    );
  }
}
