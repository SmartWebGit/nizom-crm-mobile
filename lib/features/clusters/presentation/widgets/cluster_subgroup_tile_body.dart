import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_subgroup.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_owner.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_status_badge.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_thumb.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Inside a subgroup tile: its picture, if it has one, the subject, the schedule and the teachers,
/// with "mine", "block over" or the group status as badges; [trailing] on the right.
class ClusterSubgroupTileBody extends StatelessWidget {
  const ClusterSubgroupTileBody({
    super.key,
    required this.subgroup,
    required this.owner,
    required this.trailing,
  });

  final ClusterSubgroup subgroup;
  final SubgroupOwner owner;
  final Widget? trailing;

  /// "пн · ср, 14:00 · Room 204", or "by dates, 14:00" for picked dates.
  String _schedule(AppLocalizations l10n) {
    final days = subgroup.byDates
        ? l10n.clusterByDates
        : (subgroup.lessonDays.toList()
                ..sort((a, b) => a.number.compareTo(b.number)))
              .map((day) => day.shortLabel(l10n))
              .join(' · ');
    final time = subgroup.lessonStartTime;
    return [
      [
        if (days.isNotEmpty) days,
        if (parseTime(time) != null) formatTime(time),
      ].join(', '),
      subgroup.classroomName ?? '',
    ].where((part) => part.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locked = owner == SubgroupOwner.other;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final schedule = _schedule(l10n);
    final teachers = subgroup.mentors
        .map((mentor) => mentor.fullName)
        .join(', ');
    final badges = [
      if (owner == SubgroupOwner.mine)
        StatusBadge(
          label: l10n.clusterMine,
          tone: AppTone.info,
          // The soft plate is the color of the selected row itself: it would not be seen.
          solid: !subgroup.notActivated,
        ),
      if (subgroup.blockOver)
        StatusBadge(label: l10n.clusterBlockOver, tone: AppTone.warning)
      else if (subgroup.status != GroupStatus.active && subgroup.status != null)
        GroupStatusBadge(status: subgroup.status),
    ];

    return Row(
      children: [
        if (subgroup.imageUrl case final url?) ...[
          CoverThumb(
            imageUrl: url,
            icon: LucideIcons.bookOpen,
            size: AppIconSquareSize.large,
          ),
          const SizedBox(width: AppSpacing.s2h),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subgroup.subject,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: locked ? scheme.onSurfaceVariant : null,
                ),
              ),
              if (schedule.isNotEmpty)
                Text(
                  schedule,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              if (teachers.isNotEmpty)
                Text(
                  teachers,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              if (badges.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s1h),
                Wrap(
                  spacing: AppSpacing.s1h,
                  runSpacing: AppSpacing.s1h,
                  children: badges,
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.s2),
          trailing!,
        ],
      ],
    );
  }
}
