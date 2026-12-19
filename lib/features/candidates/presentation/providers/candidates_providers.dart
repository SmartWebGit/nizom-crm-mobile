import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/features/candidates/data/candidates_repository.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/filter_value.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The status the applications list shows; `null` for all. Opens on the new ones: they are the
/// ones to ring.
class CandidatesStatusFilter extends Notifier<CandidateStatus?> {
  @override
  CandidateStatus? build() => CandidateStatus.fresh;

  void set(CandidateStatus? status) => state = status;
}

final candidatesStatusFilterProvider =
    NotifierProvider.autoDispose<CandidatesStatusFilter, CandidateStatus?>(
      CandidatesStatusFilter.new,
    );

/// What was typed in the search box above the applications.
class CandidatesSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value.trim();
}

final candidatesSearchProvider =
    NotifierProvider.autoDispose<CandidatesSearch, String>(
      CandidatesSearch.new,
    );

/// The other chips above the applications, as the web's filters; `null` = all.
final candidatesCourseProvider =
    NotifierProvider.autoDispose<FilterValue<int>, int?>(FilterValue.new);
final candidatesTimeProvider =
    NotifierProvider.autoDispose<FilterValue<PreferredTime>, PreferredTime?>(
      FilterValue.new,
    );
final candidatesLevelProvider =
    NotifierProvider.autoDispose<FilterValue<KnowledgeLevel>, KnowledgeLevel?>(
      FilterValue.new,
    );

/// The applications page by page, newest first; reloads from page 1 when a chip, the search or a
/// SuperAdmin's branch changes.
class CandidatesNotifier extends PagedNotifier<Candidate> {
  @override
  Future<PagedState<Candidate>> build() {
    ref
      ..watch(candidatesStatusFilterProvider)
      ..watch(candidatesCourseProvider)
      ..watch(candidatesTimeProvider)
      ..watch(candidatesLevelProvider)
      ..watch(candidatesSearchProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<Candidate>> fetchPage(
    int pageNumber,
    int pageSize,
  ) => ref
      .read(candidatesRepositoryProvider)
      .page(
        pageNumber: pageNumber,
        pageSize: pageSize,
        status: ref.read(candidatesStatusFilterProvider),
        search: ref.read(candidatesSearchProvider),
        centerId: ref.read(centerIdFilterProvider),
        courseId: ref.read(candidatesCourseProvider),
        preferredTime: ref.read(candidatesTimeProvider),
        knowledgeLevel: ref.read(candidatesLevelProvider),
      );
}

final candidatesProvider =
    AsyncNotifierProvider.autoDispose<
      CandidatesNotifier,
      PagedState<Candidate>
    >(CandidatesNotifier.new);

/// The Excel file of the applications on screen: the same status, search and chips, every page.
final exportCandidatesProvider = Provider<Future<ExcelFile> Function()>(
  (ref) =>
      () => ref
          .read(candidatesRepositoryProvider)
          .exportCandidates(
            status: ref.read(candidatesStatusFilterProvider),
            search: ref.read(candidatesSearchProvider),
            centerId: ref.read(centerIdFilterProvider),
            courseId: ref.read(candidatesCourseProvider),
            preferredTime: ref.read(candidatesTimeProvider),
            knowledgeLevel: ref.read(candidatesLevelProvider),
          ),
);

/// How many new applications the front desk's home lists before "All applications".
const int deskCandidatesShown = 3;

/// The newest applications nobody has handled yet, for the front desk's home.
final deskNewCandidatesProvider =
    FutureProvider.autoDispose<PaginatedResponse<Candidate>>(
      (ref) => ref
          .watch(candidatesRepositoryProvider)
          .page(
            pageNumber: 1,
            pageSize: deskCandidatesShown,
            status: CandidateStatus.fresh,
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );
