import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// A row card of the tactile kit (DESIGN.md, "AppTile"): white face, 1.5 px border, 2 px edge,
/// radius 12. [state] paints it as selected / needs attention / problem. With [onTap] it presses
/// down onto the edge, ticks and shows a chevron (unless there is a [trailing]).
///
/// [leading] is a time tile, an avatar or an icon tile; [trailing] a badge, a sum or a key row;
/// [bottom] goes under the whole row (badges, a progress bar). For a free layout use
/// [AppTile.custom].
class AppTile extends StatelessWidget {
  const AppTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.bottom,
    this.onTap,
    this.onLongPress,
    this.state = TileState.normal,
    this.showChevron,
    this.titleMaxLines = 1,
    this.subtitleMaxLines = 2,
  }) : child = null;

  /// A row card with any content inside the standard padding.
  const AppTile.custom({
    super.key,
    required Widget this.child,
    this.onTap,
    this.onLongPress,
    this.state = TileState.normal,
  }) : title = '',
       subtitle = null,
       leading = null,
       trailing = null,
       bottom = null,
       showChevron = false,
       titleMaxLines = 1,
       subtitleMaxLines = 2;

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? bottom;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final TileState state;

  /// `null`: a chevron when the row opens something and has no [trailing].
  final bool? showChevron;
  final int titleMaxLines;

  /// Lines of [subtitle]; a card with a schedule and a mentor (a group) gives 3. The subtitle
  /// can hold several lines joined with `\n`.
  final int subtitleMaxLines;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors.tile(state);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget content;
    if (child != null) {
      content = child!;
    } else {
      final chevron = showChevron ?? (onTap != null && trailing == null);
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpacing.s2h),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: titleMaxLines,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.text ?? scheme.onSurface,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.s1 / 2),
                      Text(
                        subtitle!,
                        maxLines: subtitleMaxLines,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.s2),
                trailing!,
              ],
              if (chevron) ...[
                const SizedBox(width: AppSpacing.s1),
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                  size: 22,
                ),
              ],
            ],
          ),
          if (bottom != null) ...[
            const SizedBox(height: AppSpacing.s2h),
            bottom!,
          ],
        ],
      );
    }

    return EdgePressable(
      onTap: onTap,
      onLongPress: onLongPress,
      face: colors.fill,
      edge: colors.edge,
      border: colors.border,
      borderRadius: AppRadius.mdBorder,
      edgeHeight: AppSizes.edgeTile,
      semanticsButton: onTap != null,
      selected: state == TileState.selected ? true : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2h,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: content,
          ),
        ),
      ),
    );
  }
}
