import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// The 34 soft blue tile with an edge and an icon at the start of a profile row (the same tile as
/// in "Needs attention" on Today, in blue).
class ProfileIconTile extends StatelessWidget {
  const ProfileIconTile({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return EdgePressable(
      onTap: null,
      face: colors.primarySoft,
      edge: colors.selectedBorder,
      borderRadius: AppRadius.avatarBorder,
      semanticsButton: false,
      child: SizedBox.square(
        dimension: AppSizes.avatar,
        child: Icon(icon, size: 18, color: colors.primaryText),
      ),
    );
  }
}
