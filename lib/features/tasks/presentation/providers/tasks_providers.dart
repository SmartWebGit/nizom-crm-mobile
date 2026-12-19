import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/tasks/data/tasks_repository.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_assignee.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_attachment.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_comment.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_history_item.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_scope.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// Which of the four views the list shows.
class TaskScopeController extends Notifier<TaskScope> {
  @override
  TaskScope build() => TaskScope.all;

  void set(TaskScope scope) => state = scope;
}

final taskScopeProvider =
    NotifierProvider.autoDispose<TaskScopeController, TaskScope>(
      TaskScopeController.new,
    );

/// What was typed in the search box above the tasks.
class TasksSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value.trim();
}

final tasksSearchProvider = NotifierProvider.autoDispose<TasksSearch, String>(
  TasksSearch.new,
);

/// The branch's tasks page by page; reloads from page 1 when the view, the search or a
/// SuperAdmin's branch changes.
class TasksNotifier extends PagedNotifier<StaffTask> {
  @override
  Future<PagedState<StaffTask>> build() {
    ref
      ..watch(taskScopeProvider)
      ..watch(tasksSearchProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<StaffTask>> fetchPage(int pageNumber, int pageSize) {
    return ref
        .read(tasksRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          scope: ref.read(taskScopeProvider),
          search: ref.read(tasksSearchProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final tasksProvider =
    AsyncNotifierProvider.autoDispose<TasksNotifier, PagedState<StaffTask>>(
      TasksNotifier.new,
    );

/// One task's card.
final taskDetailProvider = FutureProvider.autoDispose.family<StaffTask, int>(
  (ref, id) => ref.watch(tasksRepositoryProvider).getById(id),
);

/// The comments under a task, oldest first as the server gives them.
final taskCommentsProvider = FutureProvider.autoDispose
    .family<List<TaskComment>, int>(
      (ref, id) => ref.watch(tasksRepositoryProvider).comments(id),
    );

/// The files under a task.
final taskAttachmentsProvider = FutureProvider.autoDispose
    .family<List<TaskAttachment>, int>(
      (ref, id) => ref.watch(tasksRepositoryProvider).attachments(id),
    );

/// What happened to a task, in the server's order.
final taskHistoryProvider = FutureProvider.autoDispose
    .family<List<TaskHistoryItem>, int>(
      (ref, id) => ref.watch(tasksRepositoryProvider).history(id),
    );

/// The people a task of the branch can be given to.
final taskAssigneesProvider = FutureProvider.autoDispose<List<TaskAssignee>>(
  (ref) => ref
      .watch(tasksRepositoryProvider)
      .assignees(centerId: ref.watch(centerIdFilterProvider)),
);
