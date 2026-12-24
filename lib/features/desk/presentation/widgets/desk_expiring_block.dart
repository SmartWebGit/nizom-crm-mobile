import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/expiring_subgroup.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_alert_section.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_preview_list.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Subgroups whose dates ran out or end within a week (the banner of the web's schedule): give them
/// new dates before the class comes to a lesson that is not there. A row opens the cluster group.
/// None draws nothing.
class DeskExpiringBlock extends ConsumerWidget {
  const DeskExpiringBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final title = l10n.deskExpiringTitle;
    return DeskAlertSection<List<ExpiringSubgroup>>(
      title: title,
      value: ref.watch(deskExpiringSubgroupsProvider),
      onRetry: () => ref.invalidate(deskExpiringSubgroupsProvider),
      data: (subgroups) => subgroups.isEmpty
          ? const SizedBox.shrink()
          : DeskSection(
              title: title,
              child: DeskPreviewList(
                showAllLabel: l10n.deskShowAll,
                rows: [
                  for (final subgroup in subgroups) _row(context, subgroup),
                ],
              ),
            ),
    );
  }

  Widget _row(BuildContext context, ExpiringSubgroup subgroup) {
    final l10n = context.l10n;
    final end = subgroup.endDate;
    // A subgroup nobody launched has only the default term: its date would mislead.
    final (label, tone, state) = !subgroup.started
        ? (l10n.clustersNotLaunched, AppTone.neutral, TileState.normal)
        : subgroup.scheduleExpired
        ? (l10n.clusterBlockOver, AppTone.error, TileState.problem)
        : (l10n.deskExpiringSoon, AppTone.warning, TileState.attention);
    final caption = [
      ?subgroup.mentorName,
      if (subgroup.started && end != null)
        l10n.deskExpiringUntil(formatDayMonthShort(l10n, end)),
    ].join(' · ');
    return AppTile(
      key: ValueKey(subgroup.groupId),
      title: '${subgroup.clusterGroupName} · ${subgroup.subjectName}',
      titleMaxLines: 2,
      subtitle: caption.isEmpty ? null : caption,
      state: state,
      trailing: StatusBadge(label: label, tone: tone),
      onTap: () => context.push(AppRoutes.cohort(subgroup.clusterGroupId)),
    );
  }
}
