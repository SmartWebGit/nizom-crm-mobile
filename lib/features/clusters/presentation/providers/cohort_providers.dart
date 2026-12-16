import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohorts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule.dart';

/// The students of a cluster group, for the staff.
final cohortStudentsProvider = FutureProvider.autoDispose
    .family<List<CohortStudent>, int>(
      (ref, cohortId) =>
          ref.watch(cohortsRepositoryProvider).getStudents(cohortId),
    );

/// Those who left it.
final cohortLeftStudentsProvider = FutureProvider.autoDispose
    .family<List<CohortStudent>, int>(
      (ref, cohortId) => ref
          .watch(cohortsRepositoryProvider)
          .getStudents(cohortId, left: true),
    );

/// The lesson dates of one subgroup, `(cohortId, subgroupId)`.
final subgroupScheduleProvider = FutureProvider.autoDispose
    .family<SubgroupSchedule, (int, int)>(
      (ref, ids) =>
          ref.watch(cohortsRepositoryProvider).getSchedule(ids.$1, ids.$2),
    );

/// Every cluster group of the branch by name, to move a student to.
final cohortOptionsProvider = FutureProvider.autoDispose<List<NamedItem>>(
  (ref) => ref.watch(cohortsRepositoryProvider).getOptions(),
);
