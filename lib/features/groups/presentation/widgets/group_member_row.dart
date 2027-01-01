import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_table_header.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// One student of the group's tabs as a row card of the kit: an avatar (or a place in front of
/// it), the name and a caption under it, and columns on the right whose widths match
/// [GroupTableHeader]. With [alert] the row is a "problem" row and the caption is red; with
/// [selected] it is the signed-in student's own row.
class GroupMemberRow extends StatelessWidget {
  const GroupMemberRow({
    super.key,
    required this.id,
    required this.name,
    this.columns = const [],
    this.imageUrl,
    this.caption,
    this.badge,
    this.leading,
    this.trailing,
    this.showChevron = false,
    this.alert = false,
    this.selected = false,
    this.onTap,
    this.onLongPress,
  });

  /// Opens the student's card; `null`: the row is only read.
  final VoidCallback? onTap;

  /// The staff's steps for the student (move, left, remove…).
  final VoidCallback? onLongPress;

  /// Picks the avatar colors; never shown.
  final int id;
  final String name;
  final String? imageUrl;
  final String? caption;

  /// Under the row, over the card's whole width.
  final Widget? badge;

  /// In front of the avatar: the place in the rating.
  final Widget? leading;

  /// Placed to the right of the name/caption, before the chevron.
  final Widget? trailing;

  /// Shows a trailing chevron when the row opens a detail card.
  final bool showChevron;

  /// The right-hand cells, each [GroupTableHeader.columnWidth] wide.
  final List<Widget> columns;

  /// Something is wrong (absences in a row).
  final bool alert;

  /// The signed-in student's own row in the rating.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = caption;
    return AppTile.custom(
      onTap: onTap,
      onLongPress: onLongPress,
      state: alert
          ? TileState.problem
          : selected
          ? TileState.selected
          : TileState.normal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpacing.s2),
              ],
              UserAvatar(name: name, imageUrl: imageUrl, id: id),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (text != null)
                      Text(
                        text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: alert
                              ? context.appColors.errorText
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              for (final column in columns)
                SizedBox(
                  width: GroupTableHeader.columnWidth,
                  child: Center(child: column),
                ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.s2),
                trailing!,
              ],
              if (showChevron) ...[
                const SizedBox(width: AppSpacing.s1),
                Icon(
                  LucideIcons.chevronRight,
                  size: 22,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
          if (badge != null) ...[const SizedBox(height: AppSpacing.s1), badge!],
        ],
      ),
    );
  }
}
