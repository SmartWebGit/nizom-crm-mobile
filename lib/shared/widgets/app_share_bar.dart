import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// A thin bar as long as a share of the whole ([fraction] 0–1): helps the eye compare rows whose
/// figures are written next to it.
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
    return ClipRRect(
      borderRadius: AppRadius.smBorder,
      child: ColoredBox(
        color: colors.track,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: fraction.clamp(0, 1),
            child: SizedBox(
              height: AppSpacing.s1h,
              child: ColoredBox(color: colors.fill(tone)),
            ),
          ),
        ),
      ),
    );
  }
}
