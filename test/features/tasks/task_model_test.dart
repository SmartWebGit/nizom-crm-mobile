import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/task_history_action.dart';
import 'package:nizom_crm_mobile/core/enums/task_status.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_attachment.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_history_item.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_attachment_row.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_history_block.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

void main() {
  test('a task is read from the server answer, the deadline in Dushanbe', () {
    final task = StaffTask.fromJson(const {
      'id': 57,
      'title': 'Check the cash desk',
      'status': 3,
      'priority': 4,
      'category': 1,
      'dueDate': '2026-11-10T13:00:00+00:00',
      'approvalRequired': true,
      'isOverdue': true,
      'assignedToUserId': 21,
      'assignedToFullName': 'Madina',
      'cancelReason': '  ',
    });

    expect(task.status, TaskStatus.submitted);
    expect(task.isOverdue, isTrue);
    expect(task.assigneeId, 21);
    expect(task.dueDate, DateTime(2026, 11, 10, 18));
    expect(task.cancelReason, isNull);
  });

  test('an unknown status reads as new, a missing flag as "needs review"', () {
    final task = StaffTask.fromJson(const {'id': 1, 'status': 77});

    expect(task.status, TaskStatus.newTask);
    expect(task.approvalRequired, isTrue);
  });

  test('the history names a status by its API name', () {
    expect(TaskStatus.fromName('InProgress'), TaskStatus.inProgress);
    expect(TaskStatus.fromName('nope'), isNull);
  });

  test('a Dushanbe moment goes to the API as the matching UTC instant', () {
    expect(
      formatApiInstant(DateTime(2026, 11, 10, 18)),
      '2026-11-10T13:00:00.000Z',
    );
    // Midnight in Dushanbe is still the day before in UTC.
    expect(
      formatApiInstant(DateTime(2026, 11, 10)),
      '2026-11-09T19:00:00.000Z',
    );
  });

  test('a history entry is worded by its action; a status change by names', () {
    final l10n = AppLocalizationsRu();
    final change = TaskHistoryItem.fromJson(const {
      'actionType': 5,
      'oldValue': 'InProgress',
      'newValue': 'Submitted',
    });
    final cancelled = TaskHistoryItem.fromJson(const {'actionType': 8});
    final unknown = TaskHistoryItem.fromJson(const {'actionType': 77});

    expect(
      TaskHistoryBlock.describe(l10n, change),
      l10n.tasksHistoryStatus(
        l10n.tasksStatusInProgress,
        l10n.tasksStatusSubmitted,
      ),
    );
    expect(
      TaskHistoryBlock.describe(l10n, cancelled),
      l10n.tasksHistoryCancelled,
    );
    expect(unknown.action, TaskHistoryAction.other);
  });

  test('a file under a task reads its names, size and address', () {
    final file = TaskAttachment.fromJson({
      'id': 88,
      'fileName': '3f1c.pdf',
      'originalFileName': 'akt.pdf',
      'filePath': '/uploads/tasks/3f1c.pdf',
      'sizeBytes': 182344,
      'uploadedByUserId': 21,
      'uploadedByFullName': 'Мадина Юсупова',
    });
    expect(file.name, 'akt.pdf');
    expect(file.url, endsWith('/uploads/tasks/3f1c.pdf'));
    expect(file.uploaderId, 21);
    // Without the original name the stored one is shown.
    expect(
      TaskAttachment.fromJson({'id': 1, 'fileName': 'x.png'}).name,
      'x.png',
    );
    expect(TaskAttachmentRow.sizeLabel(AppLocalizationsRu(), 182344), '179 КБ');
    expect(
      TaskAttachmentRow.sizeLabel(AppLocalizationsRu(), 2500000),
      '2.4 МБ',
    );
  });

  test('everyone but a student reaches the task screens', () {
    for (final role in [
      Role.superAdmin,
      Role.admin,
      Role.manager,
      Role.mentor,
      Role.user,
    ]) {
      expect(canAccessPath(role, '/tasks'), isTrue, reason: '$role');
      expect(canAccessPath(role, '/tasks/57'), isTrue, reason: '$role');
    }
    expect(canAccessPath(Role.student, '/tasks'), isFalse);
    expect(canAccessPath(Role.student, '/tasks/57'), isFalse);
  });
}
