import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/tasks/data/tasks_repository.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_form.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';

final taskActionsProvider = Provider<TaskActions>(TaskActions.new);

/// What people do with a task. After each call what shows tasks reloads here, in one place.
class TaskActions {
  TaskActions(this._ref);

  final Ref _ref;

  TasksRepository get _repository => _ref.read(tasksRepositoryProvider);

  Future<void> create(TaskForm form) async {
    await _repository.create(form);
    _ref.invalidate(tasksProvider);
  }

  Future<void> update(int id, TaskForm form) async {
    await _repository.update(id, form);
    _reload(id);
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    _ref.invalidate(tasksProvider);
  }

  Future<void> assign(int id, int assigneeId) async {
    await _repository.assign(id, assigneeId);
    _reload(id);
  }

  /// The assignee takes a new or returned task into work.
  Future<void> start(int id) => _step(id, 'start');

  /// The assignee hands the task in.
  Future<void> submit(int id) => _step(id, 'submit');

  /// The reviewer accepts a submitted task.
  Future<void> approve(int id) => _step(id, 'approve');

  Future<void> sendBack(int id, String comment) async {
    await _repository.sendBack(id, comment);
    _reload(id);
  }

  Future<void> cancel(int id, String reason) async {
    await _repository.cancel(id, reason);
    _reload(id);
  }

  Future<void> addComment(int id, String comment) async {
    await _repository.addComment(id, comment);
    _ref
      ..invalidate(taskCommentsProvider(id))
      ..invalidate(taskHistoryProvider(id));
  }

  Future<void> addAttachment(int id, List<int> bytes, String fileName) async {
    await _repository.addAttachment(id, bytes, fileName);
    _ref
      ..invalidate(taskAttachmentsProvider(id))
      ..invalidate(taskHistoryProvider(id));
  }

  Future<void> deleteAttachment(int id, int attachmentId) async {
    await _repository.deleteAttachment(id, attachmentId);
    _ref
      ..invalidate(taskAttachmentsProvider(id))
      ..invalidate(taskHistoryProvider(id));
  }

  /// The file's bytes (`GET /api/tasks/{taskId}/attachments/{attachmentId}/file`), to hand to the
  /// phone's share sheet.
  Future<Uint8List> download(int taskId, int attachmentId) =>
      _repository.download(taskId, attachmentId);

  Future<void> _step(int id, String action) async {
    await _repository.step(id, action);
    _reload(id);
  }

  void _reload(int id) => _ref
    ..invalidate(taskDetailProvider(id))
    ..invalidate(taskHistoryProvider(id))
    ..invalidate(taskCommentsProvider(id))
    ..invalidate(taskAttachmentsProvider(id))
    ..invalidate(tasksProvider);
}
