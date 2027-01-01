import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_pressable_scale.dart';

/// Base card of the kit: white (dark: `#1A2438`) on the grey screen, a 1.5 px border, radius 16,
/// no shadow. A tappable row is `AppTile` (it has the pressable edge); [onTap] here is for a whole
/// card that opens something and gives a subtle tactile spring press without Material ripple.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.s4),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Makes the whole card tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final card = Material(
      color: scheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgBorder,
        side: BorderSide(color: scheme.outlineVariant, width: AppSizes.border),
      ),
      child: Padding(padding: padding, child: child),
    );
    final tap = onTap;
    if (tap == null) return card;
    return Semantics(
      button: true,
      child: AppPressableScale(
        onTap: tap,
        pressedScale: AppMotion.cardPressedScale,
        child: card,
      ),
    );
  }
}
