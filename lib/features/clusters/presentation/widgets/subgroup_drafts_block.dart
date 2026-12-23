import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_draft.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_draft_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_draft_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// "Subgroups" of a new cluster group: one row per subject of the cluster, each opened to fill
/// its mentor, time and dates; a subject taken out can be added back.
class SubgroupDraftsBlock extends StatelessWidget {
  const SubgroupDraftsBlock({
    super.key,
    required this.subjects,
    required this.drafts,
    required this.onChanged,
    this.termStart,
    this.termEnd,
    this.missing = false,
    this.enabled = true,
  });

  /// The subjects of the picked cluster; `null` while no cluster is picked.
  final List<ClusterSubject>? subjects;
  final List<SubgroupDraft> drafts;
  final ValueChanged<List<SubgroupDraft>> onChanged;

  /// The term of the new group, when it is set: the lessons have to be inside it.
  final DateTime? termStart;
  final DateTime? termEnd;

  /// The form was sent: an empty list is an error.
  final bool missing;
  final bool enabled;

  List<ClusterSubject> _free() {
    final taken = {for (final draft in drafts) draft.subjectId};
    return [
      for (final subject in subjects ?? const <ClusterSubject>[])
        if (!taken.contains(subject.subjectId)) subject,
    ];
  }

  Future<void> _open(BuildContext context, int index) async {
    final draft = drafts[index];
    final edited = await SubgroupDraftSheet.show(
      context,
      subjects: [
        ClusterSubject(
          subjectId: draft.subjectId,
          subjectName: draft.subjectName,
        ),
      ],
      draft: draft,
      termStart: termStart,
      termEnd: termEnd,
    );
    if (edited == null) return;
    onChanged([...drafts]..[index] = edited);
  }

  Future<void> _add(BuildContext context) async {
    final added = await SubgroupDraftSheet.show(
      context,
      subjects: _free(),
      termStart: termStart,
      termEnd: termEnd,
    );
    if (added != null) onChanged([...drafts, added]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final free = _free();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.clustersCohortSubgroups),
        const SizedBox(height: AppSpacing.s1),
        Text(
          subjects == null
              ? l10n.clustersCohortPickClusterFirst
              : l10n.clustersCohortSubgroupsHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        if (subjects != null && drafts.isEmpty)
          AppErrorPlate(
            message: missing
                ? l10n.clustersCohortNoSubgroups
                : l10n.clustersNoSubjects,
          ),
        for (final (index, draft) in drafts.indexed) ...[
          SubgroupDraftTile(
            draft: draft,
            enabled: enabled,
            onTap: () => _open(context, index),
            onRemove: () => onChanged([...drafts]..removeAt(index)),
          ),
          const SizedBox(height: AppSpacing.s1h),
        ],
        if (free.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s1),
          AppButton(
            label: l10n.clustersSubgroupAdd,
            icon: LucideIcons.plus,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            onPressed: enabled ? () => _add(context) : null,
          ),
        ],
      ],
    );
  }
}
