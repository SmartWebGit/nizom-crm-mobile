import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';

/// Every size of [AppIconSquare] in the tones the screens use: with an edge (profile, "Needs
/// attention", counters) and flat (journal, notification, payslip, cluster card).
class KitIconSquares extends StatelessWidget {
  const KitIconSquares({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final success = colors.soft(AppTone.success);
    final error = colors.soft(AppTone.error);
    return Wrap(
      spacing: AppSpacing.s1h,
      runSpacing: AppSpacing.s1h,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        AppIconSquare(
          icon: Icons.groups_rounded,
          background: colors.primarySoft,
          foreground: colors.primaryText,
          edge: colors.selectedBorder,
          size: AppIconSquareSize.small,
        ),
        AppIconSquare(
          icon: Icons.notes_rounded,
          background: error.background,
          foreground: error.foreground,
          size: AppIconSquareSize.dense,
        ),
        AppIconSquare(
          icon: Icons.person_outline_rounded,
          background: colors.primarySoft,
          foreground: colors.primaryText,
          edge: colors.selectedBorder,
        ),
        AppIconSquare(
          icon: Icons.menu_book_rounded,
          background: colors.warningSoft,
          foreground: colors.warningText,
          edge: colors.attentionBorder,
        ),
        AppIconSquare(
          icon: Icons.login_rounded,
          background: success.background,
          foreground: success.foreground,
          size: AppIconSquareSize.large,
        ),
        AppIconSquare(
          icon: Icons.layers_outlined,
          background: colors.primarySoft,
          foreground: colors.primaryText,
          size: AppIconSquareSize.card,
        ),
      ],
    );
  }
}
