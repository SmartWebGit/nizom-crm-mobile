import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/enums/task_history_action.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_routes.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/core/utils/provider_retry.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_action_sheet.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/receipt_complaint.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/widgets/complaint_sheet.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/classroom_timeline.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_schedule_screen.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_report.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_totals.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/daily_cash_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cashier_lines.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_outbox_store.dart';
import 'package:nizom_crm_mobile/features/journal/domain/queued_lesson.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/screens/mentor_screen.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_filters_sheet.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/reverse_operation_sheet.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/top_up_sheet.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/withdraw_sheet.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_history_item.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_history_block.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/tasks_scope_bar.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_holidays_section.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_en.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_tg.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_timeline.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_http_adapter.dart';
import '../support/memory_database.dart';
import '../support/test_app.dart';

final _ru = AppLocalizationsRu();
final _en = AppLocalizationsEn();
final _tg = AppLocalizationsTg();

void main() {
  group('PR 3 Core CRM, Finance, Audit & L10n fixes', () {
    test('formatDayMonthShort joins day and month with non-breaking space', () {
      expect(formatDayMonthShort(_ru, DateTime(2027, 1, 10)), '10\u00A0янв');
    });

    test('WalletOperation.canBeReversed blocks Discount, BalanceClamp and Reversal', () {
      expect(WalletOperation.fromKey('TopUp').canBeReversed, isTrue);
      expect(WalletOperation.fromKey('Withdraw').canBeReversed, isTrue);
      expect(WalletOperation.fromKey('MonthlyCharge').canBeReversed, isTrue);
      expect(
        WalletOperation.fromKey('ClusterMonthlyCharge').canBeReversed,
        isTrue,
      );
      expect(WalletOperation.fromKey('Adjustment').canBeReversed, isTrue);
      expect(WalletOperation.fromKey('Discount').canBeReversed, isFalse);
      expect(WalletOperation.fromKey('ClusterDiscount').canBeReversed, isFalse);
      expect(WalletOperation.fromKey('BalanceClamp').canBeReversed, isFalse);
      expect(
        WalletOperation.fromKey('AntiGravityTopUp').canBeReversed,
        isFalse,
      );

      const discountRow = CashFlowRow(
        id: 1,
        studentId: 10,
        amount: 20,
        typeKey: 'Discount',
        hasTime: true,
        isReversed: false,
      );
      expect(discountRow.canBeReversed, isFalse);

      const clampRow = CashFlowRow(
        id: 2,
        studentId: 10,
        amount: 30,
        typeKey: 'BalanceClamp',
        hasTime: true,
        isReversed: false,
      );
      expect(clampRow.canBeReversed, isFalse);
    });

    test(
      'auditRecordTitle omits raw #id and auditEnum resolves PayrollPaid',
      () {
        const unnamed = AuditRecord(
          id: 1,
          entityType: 'CenterSmsBalance',
          entityId: '27',
        );
        expect(auditRecordTitle(_ru, unnamed), isNot(contains('#27')));
        expect(
          auditOwnerLabel(
            _ru,
            const AuditRecord(
              id: 2,
              entityType: 'Student',
              entityId: '1',
              ownerType: 'Group',
              ownerId: 9,
            ),
          ),
          isNot(contains('#9')),
        );

        expect(_ru.auditEnum('SmsEventType_PayrollPaid'), 'Выплата зарплаты');
        expect(_en.auditEnum('SmsEventType_PayrollPaid'), 'Salary payout');
        expect(_tg.auditEnum('SmsEventType_PayrollPaid'), 'Пардохти маош');
      },
    );

    test('canAccessPath strictly allowlists Role.parent', () {
      expect(canAccessPath(Role.parent, '/'), isTrue);
      expect(canAccessPath(Role.parent, '/notifications'), isTrue);
      expect(canAccessPath(Role.parent, '/unknown-staff-route'), isFalse);
      expect(canAccessPath(Role.parent, '/students'), isFalse);
    });

    test(
      'JournalOutboxStore row-level upsert and remove preserve other users',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final db = memoryDatabase();
        final store = JournalOutboxStore(db, prefs);

        final u1a = QueuedLesson(
          userId: '1',
          groupId: 10,
          lessonId: 100,
          body: const {'topic': 'A'},
          queuedAt: DateTime(2026, 12, 1, 9),
        );
        final u1b = QueuedLesson(
          userId: '1',
          groupId: 10,
          lessonId: 101,
          body: const {'topic': 'B'},
          queuedAt: DateTime(2026, 12, 1, 10),
        );
        final u2 = QueuedLesson(
          userId: '2',
          groupId: 20,
          lessonId: 100,
          body: const {'topic': 'Other'},
          queuedAt: DateTime(2026, 12, 1, 11),
        );

        await store.upsert(u1a);
        await store.upsert(u1b);
        await store.upsert(u2);
        await store.removeForUser('1', [100]);

        final remaining = await store.load();
        expect(
          [
            (remaining[0].userId, remaining[0].lessonId),
            (remaining[1].userId, remaining[1].lessonId),
          ],
          [('1', 101), ('2', 100)],
        );
      },
    );

    testWidgets(
      'TopUpSheet quick-fills shortfall and WithdrawSheet fills full balance',
      (tester) async {
        await pumpApp(
          tester,
          const TopUpSheet(
            studentId: 1,
            studentName: 'Али',
            accountCode: '108192',
            totalDue: 600,
            walletBalance: 300,
          ),
          overrides: [isReadOnlyProvider.overrideWithValue(false)],
        );
        final fillBtn = find.text(_ru.topUpFillShortfall(formatTjs(300)));
        expect(fillBtn, findsOneWidget);
        await tester.tap(fillBtn);
        await tester.pumpAndSettle();
        expect(find.text('300'), findsOneWidget);

        await pumpApp(
          tester,
          const WithdrawSheet(
            studentId: 1,
            studentName: 'Али',
            accountCode: '108192',
            balance: 450,
          ),
          overrides: [isReadOnlyProvider.overrideWithValue(false)],
        );
        final allBtn = find.text(_ru.withdrawFillAll(formatTjs(450)));
        expect(allBtn, findsOneWidget);
        await tester.tap(allBtn);
        await tester.pumpAndSettle();
        expect(find.text('450'), findsOneWidget);
      },
    );

    testWidgets('ReverseOperationSheet shows charge warning and returned sum', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => ReverseOperationSheet.show(
              context,
              operation: 'Оплата обучения · 100 TJS',
              isCharge: true,
              onSubmit: ({required reason, required idempotencyKey}) async =>
                  80,
            ),
            child: const Text('open'),
          ),
        ),
        overrides: [isReadOnlyProvider.overrideWithValue(false)],
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(_ru.reverseHintCharge), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Ошибка кассира');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, _ru.reverseSubmit));
      await tester.pumpAndSettle();
      expect(find.text(_ru.reverseDoneReturned(formatTjs(80))), findsOneWidget);
    });

    test(
      'StudentsRepository.reverse parses returned amount including 0 and null',
      () async {
        final positive = FakeHttpAdapter.json({
          'statusCode': 200,
          'data': {'id': 99, 'amount': 80},
        });
        expect(
          await StudentsRepository(fakeDio(positive))
              .reverse(operationId: 10, reason: 'Ошибка', idempotencyKey: 'k1'),
          80,
        );

        final zero = FakeHttpAdapter.json({
          'statusCode': 200,
          'data': {'id': 100, 'amount': 0},
        });
        expect(
          await StudentsRepository(fakeDio(zero)).reverse(
            operationId: 11,
            reason: 'Скидка 100%',
            idempotencyKey: 'k2',
          ),
          0,
        );

        final missing = FakeHttpAdapter.json({'statusCode': 200, 'data': null});
        expect(
          await StudentsRepository(fakeDio(missing))
              .reverse(operationId: 12, reason: 'Ок', idempotencyKey: 'k3'),
          isNull,
        );
      },
    );

    test('AuditActionSheet.cardPath maps TaskItem, Course, Classroom, PayrollRecord and ignores id<=0', () {
      expect(
        AuditActionSheet.cardPath(
          const AuditRecord(id: 1, entityType: 'TaskItem', entityId: '7'),
        ),
        AppRoutes.task(7),
      );
      expect(
        AuditActionSheet.cardPath(
          const AuditRecord(id: 2, entityType: 'Course', entityId: '4'),
        ),
        AppRoutes.courseCard(4),
      );
      expect(
        AuditActionSheet.cardPath(
          const AuditRecord(id: 3, entityType: 'Classroom', entityId: '9'),
        ),
        AppRoutes.classroomCard(9),
      );
      expect(
        AuditActionSheet.cardPath(
          const AuditRecord(id: 4, entityType: 'PayrollRecord', entityId: '15'),
        ),
        AppRoutes.salaryRecord(15),
      );
      expect(
        AuditActionSheet.cardPath(
          const AuditRecord(
            id: 5,
            entityType: 'Student',
            entityId: '0',
            ownerType: 'Group',
            ownerId: 22,
          ),
        ),
        '${AppRoutes.groups}/22',
      );
    });

    testWidgets(
      'DailyCashScreen shows net when salary included, hides when excluded, and links with day query',
      (tester) async {
        final day = DateTime(2027, 1, 5);
        Uri? openedUri;
        final router = GoRouter(
          initialLocation: AppRoutes.financeDay,
          routes: [
            GoRoute(
              path: AppRoutes.financeDay,
              builder: (_, _) => const DailyCashScreen(),
            ),
            GoRoute(
              path: AppRoutes.financeIncome,
              builder: (_, state) {
                openedUri = state.uri;
                return const Scaffold(body: Text('income'));
              },
            ),
          ],
        );
        await tester.pumpWidget(
          ProviderScope(
            retry: noProviderRetry,
            overrides: [
              currentRoleProvider.overrideWithValue(Role.manager),
              cashDayProvider.overrideWith(() => _FixedCashDay(day)),
              dailyCashProvider(CashFlowType.income).overrideWith(
                (_) async => const DailyCashReport(
                  totals: CashFlowTotals(totalAmount: 1000, count: 2),
                  rows: [],
                ),
              ),
              dailyCashProvider(CashFlowType.expense).overrideWith(
                (_) async => const DailyCashReport(
                  totals: CashFlowTotals(totalAmount: 350, count: 1),
                  rows: [],
                ),
              ),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light,
              locale: AppLocales.ru,
              supportedLocales: AppLocales.supported,
              localizationsDelegates: AppLocales.delegates,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(_ru.deskCashNet), findsOneWidget);
        expect(find.text(formatTjs(650)), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text(_ru.dailyCashOpenOperations),
          200,
        );
        await tester.tap(find.text(_ru.dailyCashOpenOperations));
        await tester.pumpAndSettle();
        expect(openedUri?.path, AppRoutes.financeIncome);
        expect(openedUri?.queryParameters['from'], '2027-01-05');
        expect(openedUri?.queryParameters['to'], '2027-01-05');

        await tester.pumpWidget(const SizedBox());
        await pumpApp(
          tester,
          const DailyCashScreen(),
          scaffold: false,
          overrides: [
            currentRoleProvider.overrideWithValue(Role.admin),
            dailyCashProvider(CashFlowType.income).overrideWith(
              (_) async => const DailyCashReport(
                totals: CashFlowTotals(totalAmount: 1000, count: 2),
                rows: [],
              ),
            ),
            dailyCashProvider(CashFlowType.expense).overrideWith(
              (_) async => const DailyCashReport(
                totals: CashFlowTotals(
                  totalAmount: 200,
                  count: 1,
                  salaryExcluded: true,
                ),
                rows: [],
              ),
            ),
          ],
        );
        expect(find.text(_ru.deskCashNet), findsNothing);
      },
    );

    testWidgets(
      'ReportFiltersSheet blocks Apply when numberRange min exceeds max',
      (tester) async {
        const report = ReportDef(
          key: 'debtors',
          section: 'finance',
          sectionTitle: 'Финансы',
          title: 'Должники',
          period: ReportPeriodSpec(type: ReportPeriodType.none),
          filters: [
            ReportFilterSpec(
              key: 'debt',
              title: 'Долг',
              type: ReportFilterType.numberRange,
            ),
          ],
        );
        await pumpApp(
          tester,
          const ReportFiltersSheet(report: report, filters: {}),
        );
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), '500');
        await tester.enterText(fields.at(1), '100');
        await tester.pumpAndSettle();

        expect(find.text(_ru.reportsRangeOrderError), findsOneWidget);
        final apply = tester.widget<AppButton>(
          find.widgetWithText(AppButton, _ru.reportsApply),
        );
        expect(apply.onPressed, isNull);

        await tester.enterText(fields.at(1), '600');
        await tester.pumpAndSettle();
        expect(find.text(_ru.reportsRangeOrderError), findsNothing);
        final enabledApply = tester.widget<AppButton>(
          find.widgetWithText(AppButton, _ru.reportsApply),
        );
        expect(enabledApply.onPressed, isNotNull);
      },
    );

    testWidgets(
      'DashboardScheduleScreen gates free-now badge to today and shows empty state when conflicts filter has none',
      (tester) async {
        final today = DateTime(
          dushanbeNow().year,
          dushanbeNow().month,
          dushanbeNow().day,
        );
        final tomorrow = today.add(const Duration(days: 1));
        const timeline = ClassroomTimeline(
          classrooms: [
            TimelineClassroom(
              name: '101',
              isAvailableNow: true,
              lessons: [
                TimelineLesson(
                  groupId: 1,
                  groupName: 'English A1',
                  startTime: '10:00',
                  endTime: '11:30',
                  isConflict: false,
                ),
              ],
            ),
          ],
          lessons: 1,
          totalClassrooms: 1,
          freeNow: 1,
          conflicts: 1,
        );

        await pumpApp(
          tester,
          const DashboardScheduleScreen(),
          scaffold: false,
          overrides: [
            scheduleDayProvider.overrideWith(() => _FixedScheduleDay(tomorrow)),
            classroomTimelineProvider.overrideWith((_) async => timeline),
          ],
        );
        expect(find.text(_ru.dashboardRoomFreeNow), findsNothing);

        await tester.tap(find.text(_ru.dashboardConflictsOnly));
        await tester.pumpAndSettle();
        expect(find.byType(EmptyState), findsOneWidget);
        expect(find.text(_ru.dashboardNoConflicts), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await pumpApp(
          tester,
          const DashboardScheduleScreen(),
          scaffold: false,
          overrides: [
            scheduleDayProvider.overrideWith(() => _FixedScheduleDay(today)),
            classroomTimelineProvider.overrideWith((_) async => timeline),
          ],
        );
        expect(find.text(_ru.dashboardRoomFreeNow), findsOneWidget);
      },
    );

    testWidgets(
      'ComplaintSheet does not duplicate link text when personName is null',
      (tester) async {
        const complaint = ReceiptComplaint(
          id: 1,
          text: '',
          resolved: false,
          studentId: 42,
        );
        await pumpApp(
          tester,
          const ComplaintSheet(complaint: complaint),
          overrides: [
            currentRoleProvider.overrideWithValue(Role.manager),
            isReadOnlyProvider.overrideWithValue(false),
          ],
        );
        expect(find.text(_ru.cashOpenStudent), findsOneWidget);
      },
    );

    testWidgets('CashierLines formats count with unit and omits zero count', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const Column(
          children: [
            CashierLines(totals: CashierTotals(topUpCash: 3796, topUpCount: 6)),
            CashierLines(totals: CashierTotals()),
          ],
        ),
      );
      expect(
        find.text('${formatTjs(3796)} · ${_ru.cashCountShort(6)}'),
        findsOneWidget,
      );
      expect(find.text(formatTjs(0)), findsOneWidget);
      expect(find.textContaining('· 0'), findsNothing);
    });

    testWidgets(
      'TasksScopeBar uses FilterChipKey and TaskHistoryBlock renders comment',
      (tester) async {
        await pumpApp(
          tester,
          const Column(
            children: [TasksScopeBar(), TaskHistoryBlock(taskId: 5)],
          ),
          overrides: [
            currentRoleProvider.overrideWithValue(Role.manager),
            taskHistoryProvider(5).overrideWith(
              (_) async => [
                TaskHistoryItem(
                  id: 1,
                  action: TaskHistoryAction.statusChanged,
                  oldValue: 'InProgress',
                  newValue: 'Returned',
                  comment: 'Уточните номер',
                  authorName: 'Менеджер',
                  createdAt: DateTime(2026, 12, 10, 11, 30),
                ),
              ],
            ),
          ],
        );
        expect(find.byType(FilterChipKey), findsNWidgets(4));
        expect(find.byType(AppTimeline), findsOneWidget);
        expect(find.textContaining('Уточните номер'), findsOneWidget);
      },
    );

    testWidgets(
      'TimesheetHolidaysSection uses explicit trash icon without chevron',
      (tester) async {
        await pumpApp(
          tester,
          TimesheetHolidaysSection(
            month: TimesheetMonth(
              year: 2027,
              month: 1,
              isConfirmed: false,
              confirmedByName: null,
              confirmedAt: null,
              holidays: [
                TimesheetHoliday(
                  id: 1,
                  date: DateTime(2027),
                  name: 'Новый год',
                ),
              ],
              people: const [],
            ),
          ),
          overrides: [isReadOnlyProvider.overrideWithValue(false)],
        );
        expect(find.byIcon(LucideIcons.trash2), findsOneWidget);
        expect(find.byIcon(LucideIcons.chevronRight), findsNothing);
      },
    );

    testWidgets('MentorScreen shows not found cleanly when id <= 0', (
      tester,
    ) async {
      await pumpApp(tester, const MentorScreen(mentorId: 0), scaffold: false);
      expect(find.text(_ru.errorNotFound), findsOneWidget);
    });
  });
}

class _FixedCashDay extends CashDayController {
  _FixedCashDay(this._day);
  final DateTime _day;

  @override
  DateTime build() => _day;
}

class _FixedScheduleDay extends DashboardDayController {
  _FixedScheduleDay(this._day);
  final DateTime _day;

  @override
  DateTime build() => _day;
}
