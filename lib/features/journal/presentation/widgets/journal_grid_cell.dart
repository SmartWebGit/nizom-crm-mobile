import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_metrics.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_status_style.dart';
import 'package:nizom_crm_mobile/shared/widgets/dashed_border.dart';

/// One student at one lesson: a soft plate in the color of the attendance. In the attendance layer
/// it carries the status icon, in the grades layer the grade or "—". Not marked yet is "·", a
/// lesson that has not begun is a dashed plate with a lock (empty in a student's journal: there
/// the lock reads as "forbidden", not as "opens on the day"). A dot in the corner says there is a
/// comment. A student without a cell for this lesson leaves the place empty.
///
/// The whole cell is the touch target; `onTap == null` makes it read-only.
class JournalGridCell extends StatelessWidget {
  const JournalGridCell({
    super.key,
    required this.cell,
    required this.semanticLabel,
    required this.onTap,
    this.layer = JournalRowMode.attendance,
    this.future = false,
    this.wide = false,
    this.tint,
    this.showComment = true,
    this.lockFuture = true,
  });

  /// `null`: the student has no cell for this lesson.
  final JournalCell? cell;
  final String semanticLabel;
  final VoidCallback? onTap;
  final JournalRowMode layer;

  /// The lesson has not begun.
  final bool future;

  /// The column of an exam.
  final bool wide;

  /// The background of today's and of an exam's column.
  final Color? tint;

  /// `false`: the comment dot is not drawn (a classmate's cell in a student's journal).
  final bool showComment;

  /// `false`: a lesson that has not begun leaves the cell empty instead of a plate with a lock.
  final bool lockFuture;

  static const double _dot = 6;

  @override
  Widget build(BuildContext context) {
    final width = wide
        ? JournalGridMetrics.examWidth
        : JournalGridMetrics.cellWidth;
    final current = cell;
    // A lesson to come in a student's journal: nothing to draw and nothing to open.
    final blank =
        current == null ||
        (future && !lockFuture && current.attendance == null);
    final box = SizedBox(
      width: width,
      height: double.infinity,
      child: current == null || blank
          ? null
          : Center(child: _plate(context, current)),
    );
    final tinted = tint == null ? box : ColoredBox(color: tint!, child: box);
    if (blank) return tinted;

    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: tint ?? Colors.transparent,
        child: InkWell(enableFeedback: false, onTap: onTap, child: box),
      ),
    );
  }

  Widget _plate(BuildContext context, JournalCell current) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final status = current.attendance;
    final numbers = theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final Widget body;
    if (status == null && future) {
      body = DashedBorder(
        color: colors.inputBorder,
        radius: AppRadius.sm,
        child: Icon(LucideIcons.lock, size: 14, color: scheme.onSurfaceVariant),
      );
    } else if (status == null) {
      body = _filled(
        colors.card,
        colors.secondaryFill,
        Text('·', style: numbers?.copyWith(color: scheme.onSurfaceVariant)),
      );
    } else {
      final style = JournalStatusStyle.of(context, status);
      final grade = current.grade;
      body = _filled(
        colors.card,
        style.fill,
        layer == JournalRowMode.attendance
            ? Icon(style.icon, size: 16, color: style.text)
            : Text(
                grade == null ? '—' : formatScore(grade),
                style: numbers?.copyWith(color: style.text),
              ),
      );
    }

    return SizedBox(
      width: wide
          ? JournalGridMetrics.examTileWidth
          : JournalGridMetrics.tileWidth,
      height: JournalGridMetrics.tileHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: body),
          if (current.hasComment && showComment)
            Positioned(
              top: -AppSpacing.s1 / 2,
              right: -AppSpacing.s1 / 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primaryFill,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: _dot),
              ),
            ),
        ],
      ),
    );
  }

  /// The status colors are see-through: the card color under them keeps a tinted column (today,
  /// an exam) from mixing into the plate.
  static Widget _filled(Color base, Color color, Widget child) => DecoratedBox(
    decoration: BoxDecoration(color: base, borderRadius: AppRadius.smBorder),
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: AppRadius.smBorder),
      child: Center(child: child),
    ),
  );
}
