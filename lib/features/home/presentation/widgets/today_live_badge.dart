import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// "● Идёт · ещё 34 мин" on a plate a shade darker than the hero card.
class TodayLiveBadge extends StatelessWidget {
  const TodayLiveBadge({super.key, required this.text, required this.live});

  final String text;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
      decoration: BoxDecoration(
        color: colors.heroPlate(colors.primaryFill),
        borderRadius: AppRadius.smBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live) ...[
            Container(
              width: AppSpacing.s1h,
              height: AppSpacing.s1h,
              decoration: BoxDecoration(
                color: colors.snackSuccess,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.s1h),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSuccess,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
