import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

/// "Back" as on the canvas: a square tile with an edge, in the leading slot of an `AppBar`
/// (give the bar `leadingWidth: AppBackButton.width`). It asks the route to pop, so a `PopScope`
/// with unsaved work still gets its say. Draws nothing where there is nowhere to go back to.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  /// Screen margin plus the tile's touch area.
  static const double width = AppSpacing.screenH + 48;

  @override
  Widget build(BuildContext context) {
    if (!(ModalRoute.of(context)?.canPop ?? false)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.screenH),
      child: Center(
        child: AppIconButton(
          icon: LucideIcons.chevronLeft,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
    );
  }
}
