import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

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
      leading: EdgePressable(
        onTap: null,
        face: colors.warningSoft,
        edge: colors.attentionBorder,
        borderRadius: AppRadius.avatarBorder,
        semanticsButton: false,
        child: SizedBox.square(
          dimension: AppSizes.avatar,
          child: Icon(
            Icons.menu_book_rounded,
            size: 18,
            color: colors.warningText,
          ),
        ),
      ),
    );
  }
}
