import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_result.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/lesson_dates_result_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_schedule_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "Schedule" of a subgroup: lessons on days of the week inside a term or on picked dates, prefilled
/// with what there is now. It also gives a subgroup whose dates are over new ones ("Extend").
///
/// The web keeps this in two windows (`SetLessonDatesModal`, `RescheduleSubgroupModal`); on the
/// phone it is one form with a switch.
class SubgroupScheduleSheet extends ConsumerWidget {
  const SubgroupScheduleSheet({
    super.key,
    required this.cohortId,
    required this.subgroupId,
    required this.name,
    required this.onDatesSaved,
  });

  final int cohortId;
  final int subgroupId;

  /// The subject, under the title.
  final String name;
  final ValueChanged<LessonDatesResult> onDatesSaved;

  /// Opens the form; when the server shared the dates out itself, then shows who got which.
  static Future<void> show(
    BuildContext context, {
    required int cohortId,
    required int subgroupId,
    required String name,
  }) async {
    LessonDatesResult? result;
    await showAppSheet<bool>(
      context,
      guarded: true,
      builder: (_) => SubgroupScheduleSheet(
        cohortId: cohortId,
        subgroupId: subgroupId,
        name: name,
        onDatesSaved: (saved) => result = saved,
      ),
    );
    final saved = result;
    if (saved == null || !saved.hasNews || !context.mounted) return;
    await LessonDatesResultSheet.show(context, saved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = (cohortId, subgroupId);
    return AppSheetFrame(
      title: context.l10n.groupSchedule,
      subtitle: name,
      child: AsyncBlock(
        value: ref.watch(subgroupScheduleFormProvider(ids)),
        // The form only joins these two; one of them is what failed.
        onRetry: () => ref
          ..invalidate(subgroupScheduleProvider(ids))
          ..invalidate(clusterGroupDetailProvider(cohortId)),
        loading: const SkeletonBox(height: 240),
        data: (data) => SubgroupScheduleForm(
          subgroupId: subgroupId,
          schedule: data.schedule,
          cohort: data.cohort,
          onDatesSaved: onDatesSaved,
        ),
      ),
    );
  }
}
