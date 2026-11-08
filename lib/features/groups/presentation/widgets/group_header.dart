import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_network_image.dart';

import 'group_status_badge.dart';

/// Top of the group screen: picture, name, status, course.
class GroupHeader extends StatelessWidget {
  const GroupHeader({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = group.isCluster
        ? context.l10n.groupClusterSubgroup
        : group.courseName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: AppNetworkImage(
            url: group.imageUrl,
            fallbackText: group.name,
            borderRadius: AppRadius.lgBorder,
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(group.name, style: theme.textTheme.titleLarge),
            ),
            const SizedBox(width: AppSpacing.s2),
            GroupStatusBadge(status: group.status),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
