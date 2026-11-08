import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_network_image.dart';

import 'group_status_badge.dart';
import 'weekday_chips.dart';

/// A group in the list: picture, name, course, mentor, status, lesson days and time, classroom and
/// headcount. The whole card opens the group.
class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.group, required this.onTap});

  final Group group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final subtitle = group.isCluster
        ? l10n.groupClusterSubgroup
        : group.courseName;
    final capacity = group.classroom?.capacity;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppNetworkImage(
                url: group.imageUrl,
                fallbackText: group.name,
                width: 64,
                height: 64,
                borderRadius: AppRadius.lgBorder,
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: muted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    Text(
                      group.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      group.mentor.fullName,
                      style: muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              GroupStatusBadge(status: group.status),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          WeekdayChips(activeDays: group.lessonDays),
          const SizedBox(height: AppSpacing.s3),
          Row(
            children: [
              Icon(
                Icons.schedule,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.s1),
              Text(group.timeRange, style: muted),
              const Spacer(),
              Icon(
                Icons.meeting_room_outlined,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.s1),
              Flexible(
                child: Text(
                  group.classroom?.name ?? '—',
                  style: muted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Icon(
                Icons.people_outline,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.s1),
              Text(
                '${group.currentStudentsCount} / ${capacity ?? '—'}',
                style: muted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
