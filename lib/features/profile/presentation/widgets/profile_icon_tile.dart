import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';

/// The 34 soft blue tile with an edge and an icon at the start of a profile row (the same tile as
/// in "Needs attention" on Today, in blue).
class ProfileIconTile extends StatelessWidget {
  const ProfileIconTile({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppIconSquare(
      icon: icon,
      background: colors.primarySoft,
      foreground: colors.primaryText,
      edge: colors.selectedBorder,
    );
  }
}
