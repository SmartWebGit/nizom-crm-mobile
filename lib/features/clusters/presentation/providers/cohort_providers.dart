import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohort_discounts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohort_students_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohorts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_discount.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_lesson.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/domain/activation_preview.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The students of a cluster group, for the staff.
final cohortStudentsProvider = FutureProvider.autoDispose
    .family<List<CohortStudent>, int>(
      (ref, cohortId) =>
          ref.watch(cohortStudentsRepositoryProvider).getStudents(cohortId),
    );

/// Those who left it.
final cohortLeftStudentsProvider = FutureProvider.autoDispose
    .family<List<CohortStudent>, int>(
      (ref, cohortId) => ref
          .watch(cohortStudentsRepositoryProvider)
          .getStudents(cohortId, left: true),
    );

/// What to ask before a cluster group is launched. Read afresh each time the sheet opens: "today"
/// and the billing start may have moved since.
final cohortActivationPreviewProvider = FutureProvider.autoDispose
    .family<ActivationPreview, int>(
      (ref, cohortId) =>
          ref.watch(cohortsRepositoryProvider).activationPreview(cohortId),
    );

/// The schedule of one subgroup, `(cohortId, subgroupId)`.
final subgroupScheduleProvider = FutureProvider.autoDispose
    .family<SubgroupSchedule, (int, int)>(
      (ref, ids) =>
          ref.watch(cohortsRepositoryProvider).getSchedule(ids.$1, ids.$2),
    );

/// What the schedule form starts from, `(cohortId, subgroupId)`: the subgroup's schedule and the
/// cluster group, whose term bounds it.
final subgroupScheduleFormProvider = FutureProvider.autoDispose
    .family<({SubgroupSchedule schedule, ClusterGroup cohort}), (int, int)>((
      ref,
      ids,
    ) async {
      final schedule = ref.watch(subgroupScheduleProvider(ids).future);
      final cohort = ref.watch(clusterGroupDetailProvider(ids.$1).future);
      return (schedule: await schedule, cohort: await cohort);
    });

/// The lessons of a subgroup up to today, the latest first: who taught each.
class SubgroupLessonsNotifier extends PagedNotifier<SubgroupLesson> {
  SubgroupLessonsNotifier(this.ids);

  /// `(cohortId, subgroupId)`.
  final (int, int) ids;

  @override
  Future<PagedState<SubgroupLesson>> build() => loadFirstPage();

  @override
  Future<PaginatedResponse<SubgroupLesson>> fetchPage(int page, int size) => ref
      .read(cohortsRepositoryProvider)
      .getLessonHistory(ids.$1, ids.$2, pageNumber: page, pageSize: size);
}

final subgroupLessonsProvider = AsyncNotifierProvider.autoDispose
    .family<SubgroupLessonsNotifier, PagedState<SubgroupLesson>, (int, int)>(
      SubgroupLessonsNotifier.new,
    );

/// Every cluster group of the branch by name: to move a student to, to filter a journal by.
final cohortOptionsProvider = FutureProvider.autoDispose<List<NamedItem>>(
  (ref) => ref
      .watch(cohortsRepositoryProvider)
      .getOptions(centerId: ref.watch(centerIdFilterProvider)),
);

/// The discount in force of a student in a cluster group, `(cohortId, studentId)`; `null` when
/// there is none. Read when the discount sheet opens, so the amount is the server's, not a guess.
final cohortDiscountProvider = FutureProvider.autoDispose
    .family<CohortDiscount?, (int, int)>(
      (ref, ids) =>
          ref.watch(cohortDiscountsRepositoryProvider).current(ids.$2, ids.$1),
    );
