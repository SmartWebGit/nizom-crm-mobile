import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';

/// A weekday name over a column of [AppMonthCalendar]; Sunday in its own color. Hidden from screen
/// readers: each day cell says its full date.
class AppCalendarWeekdayLabel extends StatelessWidget {
  const AppCalendarWeekdayLabel({
    super.key,
    required this.text,
    required this.isSunday,
  });

  final String text;
  final bool isSunday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExcludeSemantics(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelMedium?.copyWith(
          color: isSunday
              ? context.appColors.errorText
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
