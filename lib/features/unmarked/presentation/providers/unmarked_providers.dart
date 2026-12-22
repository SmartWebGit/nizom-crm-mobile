import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/unmarked/data/unmarked_repository.dart';
import 'package:nizom_crm_mobile/features/unmarked/domain/unmarked_filter.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The period, group and teacher picked above the unmarked lessons.
class UnmarkedFilterController extends Notifier<UnmarkedFilter> {
  @override
  UnmarkedFilter build() => const UnmarkedFilter();

  void set(UnmarkedFilter value) => state = value;

  void reset() => state = const UnmarkedFilter();
}

final unmarkedFilterProvider =
    NotifierProvider.autoDispose<UnmarkedFilterController, UnmarkedFilter>(
      UnmarkedFilterController.new,
    );

/// A SuperAdmin must pick a branch first: the server wants `centerId` from them.
final unmarkedNeedsBranchProvider = Provider<bool>(
  (ref) =>
      ref.watch(currentRoleProvider) == Role.superAdmin &&
      ref.watch(centerIdFilterProvider) == null,
);

/// The number on the "More" tab and its line: past lessons of the branch nobody marked held, for
/// the server's default period. Zero for roles without the screen, for a SuperAdmin until a branch
/// is picked, and while it cannot be loaded.
final unmarkedCountProvider = FutureProvider<int>((ref) async {
  // The user, not only the role: another sign-in of the same role is another branch.
  final role = ref.watch(currentUserProvider)?.role;
  if (!can(role, AppAction.unmarkedLessonsView)) return 0;
  if (ref.watch(unmarkedNeedsBranchProvider)) return 0;
  final page = await ref
      .watch(unmarkedRepositoryProvider)
      .getPage(
        pageNumber: 1,
        pageSize: 1,
        centerId: ref.watch(centerIdFilterProvider),
      );
  return page.totalRecords;
});

/// The branch's unmarked lessons page by page; reloads from page 1 when a filter or a SuperAdmin's
/// branch changes.
class UnmarkedLessonsNotifier extends PagedNotifier<UnmarkedLesson> {
  @override
  Future<PagedState<UnmarkedLesson>> build() {
    ref
      ..watch(unmarkedFilterProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<UnmarkedLesson>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    return ref
        .read(unmarkedRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          filter: ref.read(unmarkedFilterProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final unmarkedLessonsProvider =
    AsyncNotifierProvider.autoDispose<
      UnmarkedLessonsNotifier,
      PagedState<UnmarkedLesson>
    >(UnmarkedLessonsNotifier.new);

/// The lessons picked to mark held; `null` while the list is not in picking mode (a tap then opens
/// the group's journal).
class UnmarkedSelection extends Notifier<Set<int>?> {
  @override
  Set<int>? build() {
    // A new filter or branch is a new list: what was picked on the old one goes.
    ref
      ..watch(unmarkedFilterProvider)
      ..watch(centerIdFilterProvider);
    return null;
  }

  void start() => state = const {};

  void stop() => state = null;

  void toggle(int lessonId) {
    final picked = state;
    if (picked == null) return;
    state = picked.contains(lessonId)
        ? ({...picked}..remove(lessonId))
        : {...picked, lessonId};
  }
}

final unmarkedSelectionProvider =
    NotifierProvider.autoDispose<UnmarkedSelection, Set<int>?>(
      UnmarkedSelection.new,
    );

final unmarkedActionsProvider = Provider<UnmarkedActions>(UnmarkedActions.new);

/// Marks picked lessons held, all or none (`PUT /api/Journal/lessons/held`, up to 200). The list,
/// the home's block and the open journals reload after it.
class UnmarkedActions {
  UnmarkedActions(this._ref);

  final Ref _ref;

  /// The most lessons the server marks in one request.
  static const maxBatch = 200;

  Future<void> markHeld(List<int> lessonIds) async {
    await _ref.read(journalActionsProvider).markHeldBulk(lessonIds);
    _ref
      ..invalidate(unmarkedLessonsProvider)
      ..invalidate(deskUnmarkedProvider)
      ..invalidate(unmarkedCountProvider);
  }
}
