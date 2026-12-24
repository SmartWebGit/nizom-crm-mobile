import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/finance/data/debt_write_offs_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_off.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_offs_filter.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_option.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_pickers_provider.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/filter_value.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The period of the forgiven debts journal; `null` for all time, the journal's default.
class DebtWriteOffsPeriod extends Notifier<FinancePeriod?> {
  @override
  FinancePeriod? build() => null;

  void set(FinancePeriod? period) => state = period;
}

final debtWriteOffsPeriodProvider =
    NotifierProvider.autoDispose<DebtWriteOffsPeriod, FinancePeriod?>(
      DebtWriteOffsPeriod.new,
    );

/// One name the journal is narrowed to, a student or a group; `null` = all. Both belong to a
/// branch, so a new branch clears them.
class DebtWriteOffsNameFilter<T> extends FilterValue<T> {
  @override
  T? build() {
    ref.watch(centerIdFilterProvider);
    return null;
  }
}

/// The group whose forgiven debts are shown, a course group or a cluster group.
final debtWriteOffsGroupProvider =
    NotifierProvider.autoDispose<
      DebtWriteOffsNameFilter<WriteOffGroup>,
      WriteOffGroup?
    >(DebtWriteOffsNameFilter.new);

/// The groups the journal can be narrowed to: the branch's course groups and cluster groups of
/// every status. While they load (or fail) only the picked one: a group picked from a row may even
/// be deleted since.
final writeOffGroupOptionsProvider = Provider.autoDispose<List<WriteOffGroup>>((
  ref,
) {
  final groups = ref.watch(anyStatusGroupOptionsProvider).value;
  final cohorts = ref.watch(cohortOptionsProvider).value;
  final options = <WriteOffGroup>[
    for (final group in groups ?? const <GroupOption>[])
      (id: group.id, isCluster: false, name: group.name),
    for (final cohort in cohorts ?? const <NamedItem>[])
      (id: cohort.id, isCluster: true, name: cohort.name),
  ];
  final picked = ref.watch(debtWriteOffsGroupProvider);
  if (picked == null || options.contains(picked)) return options;
  return [
    picked,
    for (final group in options)
      if (group.id != picked.id || group.isCluster != picked.isCluster) group,
  ];
});

/// The student whose forgiven debts are shown, picked from a row.
final debtWriteOffsStudentProvider =
    NotifierProvider.autoDispose<
      DebtWriteOffsNameFilter<WriteOffStudent>,
      WriteOffStudent?
    >(DebtWriteOffsNameFilter.new);

/// The forgiven debts of the branch page by page, newest first.
class DebtWriteOffsNotifier extends PagedNotifier<DebtWriteOff> {
  @override
  Future<PagedState<DebtWriteOff>> build() {
    ref
      ..watch(debtWriteOffsPeriodProvider)
      ..watch(debtWriteOffsStudentProvider)
      ..watch(debtWriteOffsGroupProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<DebtWriteOff>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    final range = ref.read(debtWriteOffsPeriodProvider)?.range();
    final group = ref.read(debtWriteOffsGroupProvider);
    return ref
        .read(debtWriteOffsRepositoryProvider)
        .page(
          pageNumber: pageNumber,
          pageSize: pageSize,
          from: range?.from,
          to: range?.to,
          studentId: ref.read(debtWriteOffsStudentProvider)?.id,
          groupId: group == null || group.isCluster ? null : group.id,
          clusterGroupId: group != null && group.isCluster ? group.id : null,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final debtWriteOffsProvider =
    AsyncNotifierProvider.autoDispose<
      DebtWriteOffsNotifier,
      PagedState<DebtWriteOff>
    >(DebtWriteOffsNotifier.new);

/// The Excel file of the forgiven debts on screen: the same filter, every page.
final exportDebtWriteOffsProvider = Provider<Future<ExcelFile> Function()>(
  (ref) => () {
    final range = ref.read(debtWriteOffsPeriodProvider)?.range();
    final group = ref.read(debtWriteOffsGroupProvider);
    return ref
        .read(debtWriteOffsRepositoryProvider)
        .export(
          from: range?.from,
          to: range?.to,
          studentId: ref.read(debtWriteOffsStudentProvider)?.id,
          groupId: group == null || group.isCluster ? null : group.id,
          clusterGroupId: group != null && group.isCluster ? group.id : null,
          centerId: ref.read(centerIdFilterProvider),
        );
  },
);

/// What was forgiven in the period of the income list, to tell beside it: the income report has no
/// write-offs of its own. They are rare, so one page holds a period.
final periodWriteOffsProvider = FutureProvider.autoDispose
    .family<WrittenOffSum, FinancePeriod>((ref, period) async {
      final range = period.range();
      final page = await ref
          .watch(debtWriteOffsRepositoryProvider)
          .page(
            pageNumber: 1,
            pageSize: DebtWriteOffsRepository.maxPageSize,
            from: range.from,
            to: range.to,
            centerId: ref.watch(centerIdFilterProvider),
          );
      return (
        count: page.totalRecords,
        amount: page.totalPages > 1
            ? null
            : page.data.fold<num>(0, (sum, item) => sum + item.amount),
      );
    });

/// How many forgiven months a student's card lists: write-offs are rare, one page covers them
/// (the web's block takes the same).
const studentDebtWriteOffsShown = 50;

/// One student's forgiven months, newest first, for the staff's card of the student.
final studentDebtWriteOffsProvider = FutureProvider.autoDispose
    .family<List<DebtWriteOff>, int>((ref, studentId) async {
      final page = await ref
          .watch(debtWriteOffsRepositoryProvider)
          .page(
            pageNumber: 1,
            pageSize: studentDebtWriteOffsShown,
            studentId: studentId,
          );
      return page.data;
    });
