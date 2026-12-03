import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Seven small day chips (Mon..Sun); the lesson days are filled.
class WeekdayChips extends StatelessWidget {
  const WeekdayChips({super.key, required this.activeDays});

  final Set<Weekday> activeDays;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final textStyle = Theme.of(context).textTheme.labelSmall;
    return Wrap(
      spacing: AppSpacing.s1,
      runSpacing: AppSpacing.s1,
      children: [
        for (final day in Weekday.values)
          Container(
            constraints: const BoxConstraints(minWidth: 28),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s1 + 2,
              vertical: AppSpacing.s1,
            ),
            decoration: BoxDecoration(
              color: activeDays.contains(day)
                  ? scheme.primary
                  : context.appColors.muted,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(
              day.shortLabel(l10n),
              textAlign: TextAlign.center,
              style: textStyle?.copyWith(
                fontWeight: FontWeight.w600,
                color: activeDays.contains(day)
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
