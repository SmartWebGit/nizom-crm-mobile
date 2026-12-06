import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Draws [child] (real rows built from placeholder data) as a skeleton: every text and icon
/// becomes a block in the skeleton color, the block pulses like [SkeletonGroup] (the package's
/// pulse is 1 s, as [AppMotion.skeletonPulse]; no shimmer, which is a gradient), and nothing inside can be tapped. With "Remove animations" the blocks stand still.
/// Screen readers hear one "Loading" instead of the placeholder text.
class AppSkeletonizer extends StatelessWidget {
  const AppSkeletonizer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bone = context.appColors.skeleton;
    final dim = Color.lerp(bone, Theme.of(context).colorScheme.surface, 0.5)!;
    final PaintingEffect effect = AppMotion.reduced(context)
        ? SolidColorEffect(color: bone)
        : PulseEffect(from: dim, to: bone);

    return Semantics(
      label: context.l10n.loadingLabel,
      excludeSemantics: true,
      child: Skeletonizer(effect: effect, child: child),
    );
  }
}
