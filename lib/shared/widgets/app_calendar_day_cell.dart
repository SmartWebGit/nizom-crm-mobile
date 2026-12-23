import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_key.dart';

/// One day of [AppMonthCalendar], drawn as an [AppCalendarKey]:
/// - an ordinary day: grey key with an edge, Sundays in red;
/// - today: soft blue key with a blue border;
/// - the picked day (or an end of a range): blue key, white number;
/// - a day inside a picked range: soft blue key, blue number;
/// - outside the allowed range: no key, a faded number that cannot be tapped.
class AppCalendarDayCell extends StatelessWidget {
  const AppCalendarDayCell({
    super.key,
    required this.day,
    required this.enabled,
    required this.selected,
    required this.today,
    required this.label,
    required this.onTap,
    this.inRange = false,
    this.caption,
  });

  final DateTime day;
  final bool enabled;
  final bool selected;
  final bool today;
  final bool inRange;

  /// A few letters under the number (see [AppCalendarKey.caption]).
  final String? caption;

  /// The full date for screen readers.
  final String label;
  final VoidCallback onTap;

  /// The face of the key: with its 2 px edge the key is 44, the smallest tap area.
  static const double keyHeight = AppCalendarKey.faceHeight;

  @override
  Widget build(BuildContext context) {
    return AppCalendarKey(
      text: '${day.day}',
      semanticLabel: label,
      enabled: enabled,
      selected: selected,
      current: today,
      inRange: inRange,
      caption: caption,
      alert: day.weekday == DateTime.sunday,
      onTap: onTap,
    );
  }
}
