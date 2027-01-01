import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// A thin bar as long as a share of the whole ([fraction] 0–1): glides smoothly when its share or
/// tone changes so updates read clearly without jumping.
class AppShareBar extends StatelessWidget {
  const AppShareBar({
    super.key,
    required this.fraction,
    this.tone = AppTone.info,
  });

  final double fraction;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final duration = AppMotion.resolve(context, AppMotion.base);
    return ClipRRect(
      borderRadius: AppRadius.smBorder,
      child: ColoredBox(
        color: colors.track,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: AnimatedFractionallySizedBox(
            duration: duration,
            curve: AppMotion.standard,
            widthFactor: fraction.clamp(0, 1).toDouble(),
            child: AnimatedContainer(
              duration: AppMotion.resolve(context, AppMotion.micro),
              curve: AppMotion.standard,
              height: AppSpacing.s1h,
              color: colors.fill(tone),
            ),
          ),
        ),
      ),
    );
  }
}
