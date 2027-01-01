import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/payment_state.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/features/activity/domain/activity_item.dart';
import 'package:nizom_crm_mobile/features/activity/presentation/widgets/activity_row.dart';
import 'package:nizom_crm_mobile/features/employees/data/employees_repository.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_rating_table.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/tasks/data/tasks_repository.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented_thumb.dart';

import '../support/fake_http_adapter.dart';
import '../support/test_app.dart';

void main() {
  group('Authorized document & task attachment downloads', () {
    test(
      'EmployeesRepository.document hits /Employees/document/{id}',
      () async {
        final adapter = FakeHttpAdapter(
          (_) async => ResponseBody.fromBytes([0x25, 0x50, 0x44, 0x46], 200),
        );
        final bytes = await EmployeesRepository(fakeDio(adapter)).document(42);
        expect(bytes, [0x25, 0x50, 0x44, 0x46]);
        expect(adapter.requests.single.path, '/Employees/document/42');
      },
    );

    test(
      'TasksRepository.download hits /tasks/{taskId}/attachments/{id}/file',
      () async {
        final adapter = FakeHttpAdapter(
          (_) async => ResponseBody.fromBytes([1, 2, 3], 200),
        );
        final bytes = await TasksRepository(fakeDio(adapter)).download(7, 19);
        expect(bytes, [1, 2, 3]);
        expect(adapter.requests.single.path, '/tasks/7/attachments/19/file');
      },
    );
  });

  group('PayrollContract date parsing & lastFreeDay', () {
    test(
      'parses UTC midnight as plain calendar day so lastFreeDay is valid',
      () {
        final contract = PayrollContract.fromJson({
          'id': 1,
          'effectiveFrom': '2026-11-01T00:00:00Z',
          'effectiveTo': null,
          'isCurrent': true,
          'isLocked': false,
          'components': const <Object>[],
        });
        expect(contract.effectiveFrom, DateTime(2026, 11));
        // Starting on the exact same calendar day must NOT treat effectiveFrom as strictly after.
        expect([contract].lastFreeDay(DateTime(2026, 11)), isNull);
      },
    );
  });

  group('StudentGroupOverviewItem.paymentMark', () {
    test(
      'returns awaiting when upcoming due exists even if paymentStatus=paid',
      () {
        final item = StudentGroupOverviewItem(
          groupId: 1,
          groupName: 'Python',
          courseName: 'Coding',
          paymentStatus: PaymentStatus.paid,
          upcomingDueDate: DateTime(2027, 1, 10),
          upcomingAmount: 600,
        );
        expect(item.paymentMark, PaymentState.awaiting);
      },
    );
  });

  group('JournalDraftNotifier attendance & draft comment', () {
    test(
      'marking absent zeroes grade and bonus, clearDraftComment drops comment',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        const key = (groupId: 1, lessonId: 10);
        final notifier = container.read(journalDraftProvider(key).notifier);
        const student = JournalStudentEntry(
          entryId: 99,
          studentId: 5,
          studentName: 'Али Каримов',
          attendance: AttendanceStatus.present,
          grade: 9,
          bonusPoints: 3,
        );

        notifier.setAttendance(student, AttendanceStatus.absent);
        final draft = container.read(journalDraftProvider(key));
        expect(draft.attendanceOf(student), AttendanceStatus.absent);
        expect(draft.gradeOf(student), 0);
        expect(draft.bonusOf(student), 0);

        notifier.setEntryDetails(99, comment: 'Ошибся учеником');
        expect(
          container.read(journalDraftProvider(key)).commentOf(student),
          'Ошибся учеником',
        );
        notifier.clearDraftComment(99);
        expect(
          container.read(journalDraftProvider(key)).commentOf(student),
          isNull,
        );
      },
    );
  });

  group('GroupRatingTable fallback month selection', () {
    testWidgets(
      'selects latest available past month when current month has no lessons',
      (tester) async {
        const nov = JournalMonth(2026, 11);
        const dec = JournalMonth(2026, 12);
        JournalMonth? queried;

        await pumpApp(
          tester,
          const GroupRatingTable(groupId: 42),
          overrides: [
            journalMonthsProvider(42)
                .overrideWith((ref) async => const [nov, dec]),
            journalGridProvider.overrideWith((ref, key) async {
              queried = key.period as JournalMonth;
              return const JournalMonthGrid(
                groupName: 'Python',
                year: 2026,
                month: 12,
                lessons: [],
                students: [
                  JournalGridStudent(
                    studentId: 1,
                    name: 'Малика Раджабова',
                    cells: {},
                    totalPoints: 25,
                  ),
                ],
              );
            }),
          ],
        );

        expect(queried, dec);
        expect(find.byType(AppSegmentedThumb), findsOneWidget);
        expect(find.text('Малика Раджабова'), findsOneWidget);
      },
    );
  });

  group('ActivityRow null actorName safety', () {
    testWidgets(
      'never renders literal "null" when byUser is true and actorName is null',
      (tester) async {
        final item = ActivityItem(
          id: 1,
          type: 'StudentCreated',
          title: 'Новый ученик',
          createdAt: DateTime(2027, 1, 1, 10, 30),
        );
        await pumpApp(tester, ActivityRow(item: item));
        expect(find.textContaining('null'), findsNothing);
      },
    );
  });
}
