import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_weekday_label.dart';

/// The names of the weekdays over the seven columns of a calendar, from the first day of the week
/// of the language. They are the app's own short names ("Пн", "Дш"): Flutter has none in Tajik and
/// would show the Russian ones.
class AppCalendarWeekdays extends StatelessWidget {
  const AppCalendarWeekdays({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    return Row(
      children: [
        for (var column = 0; column < 7; column++)
          if (Weekday.fromNumber((firstDay + column) % 7) case final day?)
            Expanded(
              child: AppCalendarWeekdayLabel(
                text: day.shortLabel(l10n),
                isSunday: day == Weekday.sunday,
              ),
            ),
      ],
    );
  }
}
