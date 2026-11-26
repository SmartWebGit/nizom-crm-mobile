import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

import 'group_table_header.dart';

/// One line of the group's tables (students, rating, left): an avatar (or a rank in front of it),
/// the name and a caption under it, and columns on the right whose widths match
/// [GroupTableHeader].
class GroupMemberRow extends StatelessWidget {
  const GroupMemberRow({
    super.key,
    required this.id,
    required this.name,
    required this.columns,
    this.imageUrl,
    this.caption,
    this.leading,
  });

  /// Picks the avatar colors; never shown.
  final int id;
  final String name;
  final String? imageUrl;
  final String? caption;

  /// In front of the avatar: the place in the rating.
  final Widget? leading;

  /// The right-hand cells, each [GroupTableHeader.columnWidth] wide.
  final List<Widget> columns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = caption;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.rowTall),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s2,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.s2),
            ],
            UserAvatar(name: name, imageUrl: imageUrl, id: id),
            const SizedBox(width: AppSpacing.s2h),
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
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            for (final column in columns)
              SizedBox(
                width: GroupTableHeader.columnWidth,
                child: Align(alignment: Alignment.centerRight, child: column),
              ),
          ],
        ),
      ),
    );
  }
}
