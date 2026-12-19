import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_assignee.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_attachment.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_comment.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_form.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_history_item.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_scope.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final tasksRepositoryProvider = Provider<TasksRepository>(
  (ref) => TasksRepository(ref.watch(dioProvider)),
);

/// `/api/tasks` (`nizom-docs/api/tasks.md`). The reviewers (SuperAdmin, Admin, Manager) see the
/// branch's tasks and change them; a task of another branch is a 404. None of these moves money,
/// so no `Idempotency-Key`.
class TasksRepository {
  TasksRepository(this._dio);

  final Dio _dio;

  static const _notFound = ApiException(kind: ApiErrorKind.notFound);

  /// `GET /api/tasks`: a page of tasks for the [scope] and the part of the title in [search].
  Future<PaginatedResponse<StaffTask>> getPage({
    required int pageNumber,
    required int pageSize,
    TaskScope scope = TaskScope.all,
    String search = '',
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/tasks',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (search.isNotEmpty) 'search': search,
          if (scope == TaskScope.mine) 'onlyMine': true,
          if (scope == TaskScope.review) 'onlyPendingReview': true,
          if (scope == TaskScope.overdue) 'onlyOverdue': true,
          'centerId': ?centerId,
        },
      );
      return response.page(StaffTask.fromJson);
    });
  }

  /// `GET /api/tasks/{id}`.
  Future<StaffTask> getById(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/tasks/$id');
      return response.dataObject(StaffTask.fromJson, missing: _notFound);
    });
  }

  /// `GET /api/tasks/assignable-users`: the people of the branch a task can go to, by name or
  /// phone in [search]; a SuperAdmin asks for the branch picked in the profile ([centerId]).
  Future<List<TaskAssignee>> assignees({String search = '', int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/tasks/assignable-users',
        queryParameters: {
          if (search.isNotEmpty) 'search': search,
          'centerId': ?centerId,
        },
      );
      return response.dataList(TaskAssignee.fromJson);
    });
  }

  /// `POST /api/tasks` (form-data; the answer has no id).
  Future<void> create(TaskForm form) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/tasks',
        data: FormData.fromMap({
          'Title': form.title,
          if (form.description.isNotEmpty) 'Description': form.description,
          if (form.expectedResult.isNotEmpty)
            'ExpectedResult': form.expectedResult,
          'Category': form.category.value,
          'Priority': form.priority.value,
          'AssignedToUserId': form.assigneeId,
          'DueDate': formatApiInstant(form.dueDate),
          'ApprovalRequired': form.approvalRequired,
        }),
      );
    });
  }

  /// `PUT /api/tasks/{id}`: replaces the editable fields (not for a closed task, 400).
  Future<void> update(int id, TaskForm form) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/tasks/$id',
        data: {
          'title': form.title,
          'description': form.description,
          'expectedResult': form.expectedResult,
          'category': form.category.value,
          'priority': form.priority.value,
          'dueDate': formatApiInstant(form.dueDate),
          'approvalRequired': form.approvalRequired,
        },
      );
    });
  }

  /// `DELETE /api/tasks/{id}`: a soft delete, in any status.
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/tasks/$id');
    });
  }

  /// `POST /api/tasks/{id}/assign`: another assignee; the status stays.
  Future<void> assign(int id, int assigneeId) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/tasks/$id/assign',
        data: {'assignedToUserId': assigneeId},
      );
    });
  }

  /// `POST /api/tasks/{id}/start`, `/submit`, `/approve`: no body.
  Future<void> step(int id, String action) {
    return guardApi(() async {
      await _dio.post<JsonObject>('/tasks/$id/$action');
    });
  }

  /// `POST /api/tasks/{id}/return`: back for fixes, the [comment] says what to fix.
  Future<void> sendBack(int id, String comment) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/tasks/$id/return',
        data: {'comment': comment},
      );
    });
  }

  /// `POST /api/tasks/{id}/cancel`: the [reason] is required.
  Future<void> cancel(int id, String reason) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/tasks/$id/cancel',
        data: {'reason': reason},
      );
    });
  }

  /// `GET /api/tasks/{id}/comments`.
  Future<List<TaskComment>> comments(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/tasks/$id/comments');
      return response.dataList(TaskComment.fromJson);
    });
  }

  /// `POST /api/tasks/{id}/comments`.
  Future<void> addComment(int id, String comment) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/tasks/$id/comments',
        data: {'comment': comment},
      );
    });
  }

  /// `GET /api/tasks/{id}/history`.
  Future<List<TaskHistoryItem>> history(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/tasks/$id/history');
      return response.dataList(TaskHistoryItem.fromJson);
    });
  }

  /// `GET /api/tasks/{id}/attachments`.
  Future<List<TaskAttachment>> attachments(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/tasks/$id/attachments');
      return response.dataList(TaskAttachment.fromJson);
    });
  }

  /// `POST /api/tasks/{id}/attachments` (form `file`): the reviewer or the assignee adds a file.
  Future<void> addAttachment(int id, List<int> bytes, String fileName) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/tasks/$id/attachments',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(bytes, filename: fileName),
        }),
      );
    });
  }

  /// `DELETE /api/tasks/{id}/attachments/{attachmentId}`: whoever uploaded it, or a reviewer.
  Future<void> deleteAttachment(int id, int attachmentId) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/tasks/$id/attachments/$attachmentId');
    });
  }

  /// The bytes of a file by the address from [TaskAttachment.url]. The access token goes only to
  /// our own server: an address on another host (a file store) is asked without it.
  Future<Uint8List> download(String url) {
    return guardApi(() async {
      final ours = Uri.parse(url).host == Uri.parse(_dio.options.baseUrl).host;
      final response = await (ours ? _dio : Dio()).get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      return Uint8List.fromList(bytes);
    });
  }
}
