import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_thumb.dart';

/// Every size of [AppIconSquare] in the tones the screens use: with an edge (profile, "Needs
/// attention", counters) and flat (journal, notification, payslip, cluster card); the last one is a
/// [CoverThumb] without a picture.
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
          icon: LucideIcons.users,
          background: colors.primarySoft,
          foreground: colors.primaryText,
          edge: colors.selectedBorder,
          size: AppIconSquareSize.small,
        ),
        AppIconSquare(
          icon: LucideIcons.notebookText,
          background: error.background,
          foreground: error.foreground,
          size: AppIconSquareSize.dense,
        ),
        AppIconSquare(
          icon: LucideIcons.user,
          background: colors.primarySoft,
          foreground: colors.primaryText,
          edge: colors.selectedBorder,
        ),
        AppIconSquare(
          icon: LucideIcons.bookOpen,
          background: colors.warningSoft,
          foreground: colors.warningText,
          edge: colors.attentionBorder,
        ),
        AppIconSquare(
          icon: LucideIcons.logIn,
          background: success.background,
          foreground: success.foreground,
          size: AppIconSquareSize.large,
        ),
        AppIconSquare(
          icon: LucideIcons.layers,
          background: colors.primarySoft,
          foreground: colors.primaryText,
          size: AppIconSquareSize.card,
        ),
        const CoverThumb(imageUrl: null, icon: LucideIcons.graduationCap),
      ],
    );
  }
}
