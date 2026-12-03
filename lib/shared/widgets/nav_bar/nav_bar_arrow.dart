import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';

class NavBarArrow extends StatelessWidget {
  const NavBarArrow({
    super.key,
    required this.icon,
    required this.alignment,
    required this.opacity,
  });

  final IconData icon;
  final AlignmentGeometry alignment;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Align(
          alignment: alignment,
          child: Opacity(
            opacity: opacity,
            child: Icon(
              icon,
              size: 16,
              color: context.appColors.selectedBorder,
            ),
          ),
        ),
      ),
    );
  }
}
