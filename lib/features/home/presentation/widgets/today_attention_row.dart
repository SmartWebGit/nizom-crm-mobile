import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// "Математика 9 · вчера — Посещаемость не отмечена": an attention row with a book tile; a tap
/// opens the group's journal.
class TodayAttentionRow extends StatelessWidget {
  const TodayAttentionRow({
    super.key,
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppTile(
      title: title,
      subtitle: context.l10n.todayAttendanceNotMarked,
      state: TileState.attention,
      onTap: onTap,
      leading: AppIconSquare(
        icon: LucideIcons.bookOpen,
        background: colors.warningSoft,
        foreground: colors.warningText,
        edge: colors.attentionBorder,
      ),
    );
  }
}
