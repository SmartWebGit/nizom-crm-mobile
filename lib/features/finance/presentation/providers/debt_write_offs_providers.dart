import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/finance/data/debt_write_offs_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_off.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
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

/// The group whose forgiven debts are shown; `null` = all groups. A group belongs to a branch,
/// so a new branch clears it.
class DebtWriteOffsGroup extends FilterValue<int> {
  @override
  int? build() {
    ref.watch(centerIdFilterProvider);
    return null;
  }
}

final debtWriteOffsGroupProvider =
    NotifierProvider.autoDispose<DebtWriteOffsGroup, int?>(
      DebtWriteOffsGroup.new,
    );

/// The forgiven debts of the branch page by page, newest first.
class DebtWriteOffsNotifier extends PagedNotifier<DebtWriteOff> {
  @override
  Future<PagedState<DebtWriteOff>> build() {
    ref
      ..watch(debtWriteOffsPeriodProvider)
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
    return ref
        .read(debtWriteOffsRepositoryProvider)
        .page(
          pageNumber: pageNumber,
          pageSize: pageSize,
          from: range?.from,
          to: range?.to,
          groupId: ref.read(debtWriteOffsGroupProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final debtWriteOffsProvider =
    AsyncNotifierProvider.autoDispose<
      DebtWriteOffsNotifier,
      PagedState<DebtWriteOff>
    >(DebtWriteOffsNotifier.new);

/// The Excel file of the forgiven debts on screen: the same period and group, every page.
final exportDebtWriteOffsProvider = Provider<Future<ExcelFile> Function()>(
  (ref) => () {
    final range = ref.read(debtWriteOffsPeriodProvider)?.range();
    return ref
        .read(debtWriteOffsRepositoryProvider)
        .export(
          from: range?.from,
          to: range?.to,
          groupId: ref.read(debtWriteOffsGroupProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  },
);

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
