import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/classrooms/data/classrooms_repository.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_slot.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// What was typed in the search box above the classrooms.
class ClassroomsSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value.trim();
}

final classroomsSearchProvider =
    NotifierProvider.autoDispose<ClassroomsSearch, String>(
      ClassroomsSearch.new,
    );

/// The branch's classrooms page by page; reloads from page 1 when the search or a SuperAdmin's
/// branch changes.
class ClassroomsNotifier extends PagedNotifier<Classroom> {
  @override
  Future<PagedState<Classroom>> build() {
    ref
      ..watch(classroomsSearchProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<Classroom>> fetchPage(int pageNumber, int pageSize) {
    return ref
        .read(classroomsRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          name: ref.read(classroomsSearchProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final classroomsProvider =
    AsyncNotifierProvider.autoDispose<
      ClassroomsNotifier,
      PagedState<Classroom>
    >(ClassroomsNotifier.new);

/// One classroom's card.
final classroomDetailProvider = FutureProvider.autoDispose
    .family<Classroom, int>(
      (ref, id) => ref.watch(classroomsRepositoryProvider).getById(id),
    );

/// The day a classroom's card shows; today by Dushanbe at first, any day before or after.
class ClassroomDayController extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = dushanbeNow();
    return DateTime(now.year, now.month, now.day);
  }

  void shift(int days) =>
      state = DateTime(state.year, state.month, state.day + days);

  /// Any day, before or after today.
  void pick(DateTime day) => state = DateTime(day.year, day.month, day.day);

  /// Whether [state] is today by Dushanbe.
  bool get isToday => state == build();
}

final classroomDayProvider =
    NotifierProvider.autoDispose<ClassroomDayController, DateTime>(
      ClassroomDayController.new,
    );

/// The free and taken stretches of a classroom on the chosen day.
final classroomSlotsProvider = FutureProvider.autoDispose
    .family<List<ClassroomSlot>, int>(
      (ref, id) => ref
          .watch(classroomsRepositoryProvider)
          .daySlots(id, ref.watch(classroomDayProvider)),
    );
