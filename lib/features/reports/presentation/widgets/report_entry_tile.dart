import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A line of the reports list: a coloured icon tile, the report's name, an optional hint under it
/// and a chevron.
class ReportEntryTile extends StatelessWidget {
  const ReportEntryTile({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final AppTone tone;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors.soft(tone);
    return AppTile(
      leading: AppIconSquare(
        icon: icon,
        background: colors.background,
        foreground: colors.foreground,
        size: AppIconSquareSize.dense,
      ),
      title: title,
      subtitle: subtitle,
      onTap: onTap,
    );
  }
}
