import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/cluster_staff.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_schedule_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';

/// "No new lesson dates, the last one is ..." on the screen of a subgroup whose lessons have run
/// out: a reminder, not a lock, the journal of the past lessons stays open. The staff pick the next
/// dates (or a longer term) from here; a mentor is told who does it. Nothing while there are
/// lessons ahead.
class SubgroupExpiredNotice extends ConsumerWidget {
  const SubgroupExpiredNotice({
    super.key,
    required this.cohortId,
    required this.subgroupId,
    required this.name,
  });

  final int cohortId;
  final int subgroupId;

  /// What the subgroup is called in the form.
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref
        .watch(subgroupScheduleProvider((cohortId, subgroupId)))
        .value;
    if (schedule == null || !schedule.blockOver) return const SizedBox.shrink();
    final l10n = context.l10n;
    final staff = isClusterStaff(ref.watch(currentRoleProvider));
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s4),
      child: AppNotice(
        icon: LucideIcons.calendarX2,
        tone: AppTone.warning,
        title: l10n.clustersExpiredTitle(formatDate(schedule.endDate)),
        message: staff
            ? l10n.clustersExpiredHint
            : l10n.clustersExpiredAskStaff,
        actionLabel: schedule.byDates
            ? l10n.clustersPickNewDates
            : l10n.clustersExtendTerm,
        actionLocked: ref.watch(isReadOnlyProvider),
        onAction: staff
            ? () => SubgroupScheduleSheet.show(
                context,
                cohortId: cohortId,
                subgroupId: subgroupId,
                name: name,
              )
            : null,
      ),
    );
  }
}
