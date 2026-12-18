import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// The sheet of a month: the standard header (title and "×") and the twelve months of a year
/// ("‹ 2026 ▾ ›", a tap on the year opens the years). Tapping a month returns its first day as a
/// [SheetChoice]; closing the sheet any other way returns `null`.
class AppMonthYearSheet extends StatelessWidget {
  const AppMonthYearSheet({
    super.key,
    required this.title,
    required this.selected,
    required this.first,
    required this.last,
    this.isAllowed,
  });

  final String title;

  /// The month on screen now (its first day).
  final DateTime selected;
  final DateTime first;
  final DateTime last;

  /// On top of the range: whether a month may be picked (the journal: months with lessons).
  final bool Function(DateTime month)? isAllowed;

  @override
  Widget build(BuildContext context) {
    return AppSheetFrame(
      title: title,
      gap: AppSpacing.s3,
      child: AppMonthCalendar(
        initial: selected,
        first: first,
        last: last,
        selected: selected,
        pickMonth: true,
        isMonthEnabled: isAllowed,
        onPicked: (month) =>
            Navigator.of(context).pop(SheetChoice<DateTime>(month)),
      ),
    );
  }
}
