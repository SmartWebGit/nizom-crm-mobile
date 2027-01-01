import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/payment_state.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/activity/domain/activity_item.dart';
import 'package:nizom_crm_mobile/features/activity/presentation/widgets/activity_row.dart';
import 'package:nizom_crm_mobile/features/employees/data/employees_repository.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employee_more_button.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_rating_table.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/proportion_bars.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_month_actions.dart';
import 'package:nizom_crm_mobile/features/tasks/data/tasks_repository.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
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
    test('parses UTC midnight as plain calendar day', () {
      final contract = PayrollContract.fromJson({
        'id': 1,
        'effectiveFrom': '2026-11-01T00:00:00Z',
        'effectiveTo': null,
        'isCurrent': true,
        'isLocked': false,
        'components': const <Object>[],
      });
      expect(contract.effectiveFrom, DateTime(2026, 11));
      expect([contract].lastFreeDay(DateTime(2026, 11)), isNull);
    });
  });

  group('StudentGroupOverviewItem.paymentMark', () {
    test('returns awaiting when upcoming due exists even if paid', () {
      final item = StudentGroupOverviewItem(
        groupId: 1,
        groupName: 'Python',
        courseName: 'Coding',
        paymentStatus: PaymentStatus.paid,
        upcomingDueDate: DateTime(2027, 1, 10),
        upcomingAmount: 600,
      );
      expect(item.paymentMark, PaymentState.awaiting);
    });
  });

  group('JournalDraftNotifier attendance & draft comment', () {
    test(
      'absent zeroes positive grade/bonus only and keeps nulls untouched',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        const key = (groupId: 1, lessonId: 10);
        final notifier = container.read(journalDraftProvider(key).notifier);
        const graded = JournalStudentEntry(
          entryId: 99,
          studentId: 5,
          studentName: 'Али Каримов',
          attendance: AttendanceStatus.present,
          grade: 9,
          bonusPoints: 3,
        );
        const ungraded = JournalStudentEntry(
          entryId: 100,
          studentId: 6,
          studentName: 'Мадина Саидова',
        );

        notifier.setAttendance(graded, AttendanceStatus.absent);
        notifier.setAttendance(ungraded, AttendanceStatus.absent);
        final draft = container.read(journalDraftProvider(key));
        expect(draft.gradeOf(graded), 0);
        expect(draft.bonusOf(graded), 0);
        expect(draft.gradeOf(ungraded), isNull);
        expect(draft.bonusOf(ungraded), isNull);

        notifier.setEntryDetails(
          99,
          comment: 'Ошибся',
          category: CommentCategory.homework,
        );
        notifier.clearDraftComment(99, dropCategory: false);
        final keptCategory = container.read(journalDraftProvider(key));
        expect(keptCategory.commentOf(graded), isNull);
        expect(keptCategory.categoryOf(graded), CommentCategory.homework);

        notifier.setEntryDetails(99, comment: 'Новый');
        notifier.clearDraftComment(99);
        final cleared = container.read(journalDraftProvider(key));
        expect(cleared.commentOf(graded), isNull);
        expect(cleared.categoryOf(graded), isNull);
      },
    );
  });

  group('GroupRatingTable fallback month selection', () {
    testWidgets('selects latest available past month when current is absent', (
      tester,
    ) async {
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
    });
  });

  group('Layout alignment & null actorName safety', () {
    testWidgets('FinanceLine and ProportionBars right-align short values', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        const Column(
          children: [
            FinanceLine(label: 'Всего за месяц', value: '500 TJS'),
            ProportionBars(
              lines: [
                ProportionLine(
                  label: 'Наличные',
                  value: '12',
                  bars: [(fraction: 0.5, tone: AppTone.success)],
                ),
              ],
            ),
          ],
        ),
      );
      final lineBox = tester.getRect(find.byType(FinanceLine));
      final valueBox = tester.getRect(find.text('500 TJS'));
      expect(valueBox.right, closeTo(lineBox.right, 1));
    });

    testWidgets('ActivityRow never renders literal "null" actorName', (
      tester,
    ) async {
      final item = ActivityItem(
        id: 1,
        type: 'StudentCreated',
        title: 'Новый ученик',
        createdAt: DateTime(2027, 1, 1, 10, 30),
      );
      await pumpApp(tester, ActivityRow(item: item));
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('RBAC guards for Employees and SalaryMonthActions', () {
    testWidgets(
      'EmployeeMoreButton hides actions for non-audit admin on peer',
      (tester) async {
        const peerAdmin = Employee(
          id: 7,
          fullName: 'Админ Коллега',
          role: Role.admin,
        );
        late bool adminVisible;
        late bool managerVisible;
        await pumpApp(
          tester,
          Consumer(
            builder: (_, ref, _) {
              adminVisible = EmployeeMoreButton.visibleFor(ref, peerAdmin);
              return const SizedBox.shrink();
            },
          ),
          overrides: [
            currentRoleProvider.overrideWithValue(Role.admin),
            currentUserProvider.overrideWithValue(
              const AuthUser(id: '3', fullName: 'Я', role: Role.admin),
            ),
          ],
        );
        await pumpApp(
          tester,
          Consumer(
            builder: (_, ref, _) {
              managerVisible = EmployeeMoreButton.visibleFor(ref, peerAdmin);
              return const SizedBox.shrink();
            },
          ),
          overrides: [
            currentRoleProvider.overrideWithValue(Role.manager),
            currentUserProvider.overrideWithValue(
              const AuthUser(id: '7', fullName: 'Менеджер', role: Role.manager),
            ),
          ],
        );
        expect(adminVisible, isFalse);
        expect(managerVisible, isTrue);
      },
    );

    testWidgets('SalaryMonthActions hides buttons for Mentor role', (
      tester,
    ) async {
      const month = PayrollMonthClose(
        totals: PayrollCloseTotals(
          staffCount: 5,
          notCalculatedCount: 2,
          calculatedCount: 2,
          approvedCount: 1,
        ),
      );
      await pumpApp(
        tester,
        const SalaryMonthActions(month: month),
        overrides: [currentRoleProvider.overrideWithValue(Role.mentor)],
      );
      expect(find.byType(AppButton), findsNothing);
    });
  });
}
