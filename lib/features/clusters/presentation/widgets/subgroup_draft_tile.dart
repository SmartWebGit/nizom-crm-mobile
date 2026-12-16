import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_draft.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One subgroup in the form of a new cluster group: the subject, then "mentor · 14:00–15:30 ·
/// 12 dates". One that still misses something is the "attention" row saying what to fill; a tap
/// opens it, the cross takes it out.
class SubgroupDraftTile extends ConsumerWidget {
  const SubgroupDraftTile({
    super.key,
    required this.draft,
    required this.onTap,
    required this.onRemove,
    this.enabled = true,
  });

  final SubgroupDraft draft;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mentors =
        ref.watch(activeMentorOptionsProvider).value ?? const <MentorOption>[];
    final mentor = mentors
        .where((option) => option.id == draft.mentorId)
        .firstOrNull;
    final complete = draft.isComplete;

    return AppTile(
      title: draft.subjectName,
      subtitle: complete
          ? [
              ?mentor?.fullName,
              '${formatTime(draft.start)}–${formatTime(draft.end)}',
              l10n.clustersSubgroupDatesCount(draft.dates.length),
            ].join(' · ')
          : l10n.clustersCohortSubgroupIncomplete,
      state: complete ? TileState.normal : TileState.attention,
      showChevron: false,
      onTap: enabled ? onTap : null,
      trailing: AppIconButton(
        icon: LucideIcons.x,
        variant: AppIconButtonVariant.secondary,
        tooltip: l10n.groupMentorRemove,
        onPressed: enabled ? onRemove : null,
      ),
    );
  }
}
