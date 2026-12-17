import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_slide_switcher.dart';

/// The twelve months of one [year] of `AppMonthCalendar` as keys, three in a row. This month is
/// soft blue, the [selected] one blue; a month outside the allowed range is faded. Another year
/// slides in from the side it comes from.
class AppCalendarMonthsView extends StatelessWidget {
  const AppCalendarMonthsView({
    super.key,
    required this.year,
    required this.isEnabled,
    required this.selected,
    required this.onPicked,
  });

  final int year;

  /// Whether the month (its first day) can be picked.
  final bool Function(DateTime month) isEnabled;

  /// The first day of the picked month, if any.
  final DateTime? selected;
  final ValueChanged<DateTime> onPicked;

  static const int _columns = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = dushanbeNow();
    final selected = this.selected;

    Widget key(int number) {
      final month = DateTime(year, number);
      return AppCalendarKey(
        // The year is in the header.
        text: formatMonthName(l10n, number),
        semanticLabel: formatMonthYear(l10n, number, year),
        enabled: isEnabled(month),
        selected:
            selected != null &&
            selected.year == year &&
            selected.month == number,
        current: now.year == year && now.month == number,
        onTap: () => onPicked(month),
      );
    }

    return AppSlideSwitcher<int>(
      value: year,
      clip: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var row = 0; row < 12 ~/ _columns; row++)
            Row(
              children: [
                for (var column = 0; column < _columns; column++) ...[
                  if (column > 0) const SizedBox(width: AppSpacing.s2),
                  Expanded(child: key(row * _columns + column + 1)),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
