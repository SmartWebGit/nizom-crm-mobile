import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/dashed_border.dart';

/// The dashed card of a lesson still to come: "Upcoming lesson · marks open on the day of the
/// lesson" (DESIGN.md, "Журнал · день"); for a student ([viewer]) "grades and attendance will
/// appear after the lesson". It is not pressed: nothing can be done with it.
class JournalFutureCard extends StatelessWidget {
  const JournalFutureCard({super.key, this.viewer = false});

  final bool viewer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;

    return DashedBorder(
      color: colors.disabledFill,
      radius: AppRadius.md,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s2h),
        child: Row(
          children: [
            AppIconSquare(
              size: AppIconSquareSize.dense,
              icon: LucideIcons.lock,
              background: colors.track,
              foreground: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.s2h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.journalFutureTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    viewer
                        ? l10n.journalFutureHintViewer
                        : l10n.journalFutureHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
