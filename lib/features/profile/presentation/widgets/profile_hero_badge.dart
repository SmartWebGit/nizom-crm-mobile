import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// A word on a plate a shade darker than the hero card.
class ProfileHeroBadge extends StatelessWidget {
  const ProfileHeroBadge({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final onFace = context.appColors.onSuccess;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appColors.heroPlate(context.appColors.primaryFill),
        borderRadius: AppRadius.smBorder,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s2,
          vertical: AppSpacing.s1,
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: onFace, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
