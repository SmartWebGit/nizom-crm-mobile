import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/past_edit.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule_draft.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_days_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';

/// A subgroup's lessons on days of the week: the days and the term, which stays inside the cluster
/// group's one. When that one is over there is nowhere to extend to, so it says what to do first.
class SubgroupWeekFields extends StatelessWidget {
  const SubgroupWeekFields({
    super.key,
    required this.draft,
    required this.cohort,
    required this.pastRules,
    required this.onChanged,
    this.missing = false,
    this.enabled = true,
  });

  final SubgroupScheduleDraft draft;
  final ClusterGroup cohort;

  /// Whether the term may be moved into the past.
  final PastEditRules pastRules;
  final ValueChanged<SubgroupScheduleDraft> onChanged;

  /// The form was sent with something empty.
  final bool missing;
  final bool enabled;

  DateTime? _earliest(DateTime? cohortStart) {
    final allowed = pastRules.minDateFor(draft.saved.startDate);
    if (allowed == null) return cohortStart;
    if (cohortStart == null) return allowed;
    return cohortStart.isAfter(allowed) ? cohortStart : allowed;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cohortStart = parseDay(cohort.startDate);
    final cohortEnd = parseDay(cohort.endDate);
    final cohortOver = cohortEnd != null && isBeforeDushanbeToday(cohortEnd);
    final forbidden =
        pastRules.validate(isPast: draft.changesPast) ==
        PastEditError.forbidden;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupDaysField(
          value: draft.days,
          enabled: enabled,
          errorText: missing && draft.days.isEmpty
              ? l10n.groupFormDaysMissing
              : null,
          onChanged: (days) => onChanged(draft.copyWith(days: days)),
        ),
        const SizedBox(height: AppSpacing.s3),
        AppDateRangeField(
          label: l10n.clustersSubgroupTerm,
          from: draft.from,
          to: draft.to,
          minDate: _earliest(cohortStart),
          maxDate: cohortEnd,
          enabled: enabled,
          errorText: forbidden
              ? l10n.errorPastEditForbidden
              : missing && !draft.termIsValid
              ? l10n.clustersSubgroupTermMissing
              : null,
          onChanged: (from, to) =>
              onChanged(draft.copyWith(from: from, to: to)),
        ),
        if (cohortOver) ...[
          const SizedBox(height: AppSpacing.s3),
          AppNotice(
            icon: LucideIcons.calendarX2,
            tone: AppTone.warning,
            message: l10n.clustersCohortTermOver(formatDate(cohortEnd)),
          ),
        ] else if (cohortStart != null && cohortEnd != null) ...[
          const SizedBox(height: AppSpacing.s1h),
          Text(
            l10n.clustersSubgroupTermHint(
              formatDate(cohortStart),
              formatDate(cohortEnd),
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
