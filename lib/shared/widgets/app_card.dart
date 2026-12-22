import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Base card of the kit: white (dark: `#1A2438`) on the grey screen, a 1.5 px border, radius 16,
/// no shadow. A tappable row is `AppTile` (it has the pressable edge); [onTap] here is for a whole
/// card that opens something.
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
    return Material(
      color: scheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgBorder,
        side: BorderSide(color: scheme.outlineVariant, width: AppSizes.border),
      ),
      child: InkWell(
        enableFeedback: false,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
