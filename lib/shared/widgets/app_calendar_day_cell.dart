import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// One day of [AppMonthCalendar]: the number in a circle, filled when selected, marked for today,
/// dimmed and not tappable when outside the allowed range.
class AppCalendarDayCell extends StatelessWidget {
  const AppCalendarDayCell({
    super.key,
    required this.day,
    required this.enabled,
    required this.selected,
    required this.today,
    required this.label,
    required this.onTap,
  });

  final DateTime day;
  final bool enabled;
  final bool selected;
  final bool today;
  final String label;
  final VoidCallback onTap;

  static const double _circle = 40;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final isSunday = day.weekday == DateTime.sunday;

    final Color foreground;
    if (selected) {
      foreground = scheme.onPrimary;
    } else if (!enabled) {
      foreground = scheme.onSurfaceVariant.withValues(alpha: 0.4);
    } else if (isSunday) {
      foreground = colors.errorText;
    } else {
      foreground = scheme.onSurface;
    }

    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: enabled ? onTap : null,
        customBorder: const CircleBorder(),
        child: Center(
          child: AnimatedContainer(
            duration: AppMotion.resolve(context, AppMotion.fast),
            curve: AppMotion.curve,
            width: _circle,
            height: _circle,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? colors.primaryFill : Colors.transparent,
              border: today && !selected
                  ? Border.all(color: colors.primaryText)
                  : null,
            ),
            child: Text(
              '${day.day}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: foreground,
                fontWeight: selected || today
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
