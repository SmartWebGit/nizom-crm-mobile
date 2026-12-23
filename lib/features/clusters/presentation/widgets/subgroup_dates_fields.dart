import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule_draft.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/lesson_dates_field.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/start_new_block_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';

/// A subgroup's lessons on picked dates: the dates with their mentors and, when new dates go past
/// the end of a block that is still running, the question whether they open the next one.
class SubgroupDatesFields extends StatelessWidget {
  const SubgroupDatesFields({
    super.key,
    required this.draft,
    required this.cohort,
    required this.onChanged,
    this.missing = false,
    this.enabled = true,
  });

  final SubgroupScheduleDraft draft;
  final ClusterGroup cohort;
  final ValueChanged<SubgroupScheduleDraft> onChanged;

  /// The form was sent with something empty.
  final bool missing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cohortEnd = parseDay(cohort.endDate);
    final cohortOver = cohortEnd != null && isBeforeDushanbeToday(cohortEnd);
    final block = draft.saved.currentBlock;
    const gap = SizedBox(height: AppSpacing.s3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LessonDatesField(
          value: draft.lessons,
          mentors: draft.saved.mentors,
          termStart: cohort.startDate,
          termEnd: cohortEnd,
          missing: missing,
          enabled: enabled && !cohortOver,
          onChanged: (lessons) => onChanged(draft.copyWith(lessons: lessons)),
        ),
        if (cohortOver) ...[
          gap,
          AppNotice(
            icon: LucideIcons.calendarX2,
            tone: AppTone.warning,
            message: context.l10n.clustersCohortTermOver(formatDate(cohortEnd)),
          ),
        ],
        if (block != null && draft.asksNewBlock) ...[
          gap,
          StartNewBlockRow(
            block: block,
            value: draft.startNewBlock,
            onChanged: enabled
                ? (value) => onChanged(draft.copyWith(startNewBlock: value))
                : null,
          ),
        ],
      ],
    );
  }
}
