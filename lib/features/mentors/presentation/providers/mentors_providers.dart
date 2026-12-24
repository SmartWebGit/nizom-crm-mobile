import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/features/mentors/data/mentors_repository.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/filter_value.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// What was typed in the search box above the teachers.
class MentorsSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value.trim();
}

final mentorsSearchProvider =
    NotifierProvider.autoDispose<MentorsSearch, String>(MentorsSearch.new);

/// The gender chip above the teachers (the web's filter); `null` = all.
final mentorsGenderProvider =
    NotifierProvider.autoDispose<FilterValue<Gender>, Gender?>(FilterValue.new);

/// The branch's teachers page by page; reloads from page 1 when the search, the chip or a
/// SuperAdmin's branch changes.
class MentorsNotifier extends PagedNotifier<MentorProfile> {
  @override
  Future<PagedState<MentorProfile>> build() {
    ref
      ..watch(mentorsSearchProvider)
      ..watch(mentorsGenderProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<MentorProfile>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    return ref
        .read(mentorsRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          search: ref.read(mentorsSearchProvider),
          centerId: ref.read(centerIdFilterProvider),
          gender: ref.read(mentorsGenderProvider),
        );
  }
}

final mentorsProvider =
    AsyncNotifierProvider.autoDispose<
      MentorsNotifier,
      PagedState<MentorProfile>
    >(MentorsNotifier.new);

/// One teacher's card.
final mentorDetailProvider = FutureProvider.autoDispose
    .family<MentorProfile, int>(
      (ref, id) => ref.watch(mentorsRepositoryProvider).getById(id),
    );

/// A teacher's work as the staff see it: the numbers, the groups, the week, the last lessons, what
/// happened lately and, for those who may see pay, the salary month by month.
final mentorOverviewProvider = FutureProvider.autoDispose
    .family<MentorDashboard, int>(
      (ref, id) =>
          ref.watch(userRepositoryProvider).mentorDashboard(mentorId: id),
    );

/// The Excel file of the teachers on screen: the same search and chip, every page.
final exportMentorsProvider = Provider<Future<ExcelFile> Function()>(
  (ref) =>
      () => ref
          .read(mentorsRepositoryProvider)
          .exportMentors(
            search: ref.read(mentorsSearchProvider),
            centerId: ref.read(centerIdFilterProvider),
            gender: ref.read(mentorsGenderProvider),
          ),
);
