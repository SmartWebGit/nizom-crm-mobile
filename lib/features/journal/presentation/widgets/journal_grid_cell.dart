import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/dashed_border.dart';

import 'journal_grid_metrics.dart';
import 'journal_status_style.dart';

/// One student at one lesson, as a square: the attendance icon on a tinted fill, with the grade
/// under it. A small bubble in the corner says there is a comment. A student without a cell for
/// this lesson leaves the place empty. Not marked yet is a dashed square, except for a lesson that
/// has not begun, which stays blank.
///
/// The whole cell is the touch target; `onTap == null` makes it read-only.
class JournalGridCell extends StatelessWidget {
  const JournalGridCell({
    super.key,
    required this.cell,
    required this.semanticLabel,
    required this.onTap,
    this.showUnmarked = true,
  });

  /// `null`: the student has no cell for this lesson.
  final JournalCell? cell;
  final String semanticLabel;
  final VoidCallback? onTap;

  /// Draw the dashed square for a cell that is not marked. Off for a lesson that has not begun.
  final bool showUnmarked;

  @override
  Widget build(BuildContext context) {
    final current = cell;
    if (current == null) {
      return const SizedBox(
        width: JournalGridMetrics.cellWidth,
        height: JournalGridMetrics.rowHeight,
      );
    }

    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: JournalGridMetrics.cellWidth,
            height: JournalGridMetrics.rowHeight,
            child: Center(child: _tile(context, current)),
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, JournalCell current) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final status = current.attendance;

    final Widget body;
    if (status == null) {
      body = showUnmarked
          ? DashedBorder(
              color: colors.inputBorder,
              radius: AppRadius.sm,
              child: Center(
                child: Container(
                  width: AppSpacing.s3,
                  height: 2,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          : const SizedBox.shrink();
    } else {
      final style = JournalStatusStyle.of(context, status);
      final grade = current.grade;
      body = DecoratedBox(
        decoration: BoxDecoration(
          color: style.fill,
          borderRadius: AppRadius.smBorder,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(style.icon, size: 16, color: style.text),
            if (grade != null)
              Text(
                formatScore(grade),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: style.text,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
      );
    }

    return SizedBox(
      width: JournalGridMetrics.tileSize,
      height: JournalGridMetrics.tileSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: body),
          if (current.hasComment)
            Positioned(
              top: -AppSpacing.s1,
              right: -AppSpacing.s1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chat_bubble,
                  size: 14,
                  color: colors.primaryText,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
