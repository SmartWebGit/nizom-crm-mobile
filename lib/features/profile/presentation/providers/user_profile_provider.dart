import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';

/// Full profile of the signed-in user. Auto-disposed, so leaving the tab and coming back reloads it.
final userProfileProvider = FutureProvider.autoDispose<UserProfile>(
  (ref) => ref.watch(userRepositoryProvider).me(),
);

/// Mentor dashboard (`GET /api/Mentor/dashboard`), loaded for `Role.mentor`.
final mentorDashboardProvider = FutureProvider.autoDispose<MentorDashboard>(
  (ref) => ref.watch(userRepositoryProvider).mentorDashboard(),
);

/// Mentor payroll history (`GET /api/MyPayroll/records`), independent from the dashboard so one
/// failure never blanks out the rest of the mentor profile.
final mentorPayrollProvider = FutureProvider.autoDispose
    .family<List<MentorSalaryItem>, int?>(
      (ref, year) =>
          ref.watch(userRepositoryProvider).myPayrollRecords(year: year),
    );

/// Student study KPI summary (`GET /api/Student/{id}/summary`).
final studentStudySummaryProvider = FutureProvider.autoDispose
    .family<StudentStudySummary, int>(
      (ref, studentId) =>
          ref.watch(userRepositoryProvider).studentStudySummary(studentId),
    );

/// Student monthly payment summary (`GET /api/Student/{id}/payment-summary`).
final studentPaymentSummaryProvider = FutureProvider.autoDispose
    .family<StudentPaymentSummary, int>(
      (ref, studentId) =>
          ref.watch(userRepositoryProvider).studentPaymentSummary(studentId),
    );

/// Combined KPI block data for a student: waits for both study summary and payment summary so
/// "To pay" never flashes "Not specified" while loading or masks a real network error.
/// A 403 on payment summary hides only the payment KPI tile instead of failing the whole KPI block.
final studentKpiBlockProvider = FutureProvider.autoDispose
    .family<
      ({StudentStudySummary summary, StudentPaymentSummary? payment}),
      int
    >((ref, studentId) async {
      final summaryFuture = ref.watch(
        studentStudySummaryProvider(studentId).future,
      );
      final paymentFuture = ref
          .watch(studentPaymentSummaryProvider(studentId).future)
          .then<StudentPaymentSummary?>((value) => value)
          .catchError(
            (Object error) => null,
            test: (error) =>
                error is ApiException && error.kind == ApiErrorKind.forbidden,
          );
      final results = await Future.wait<Object?>([
        summaryFuture,
        paymentFuture,
      ]);
      return (
        summary: results[0] as StudentStudySummary,
        payment: results[1] as StudentPaymentSummary?,
      );
    });

/// Student wallet account (`GET /api/StudentAccounts/student/{id}`).
final studentWalletAccountProvider = FutureProvider.autoDispose
    .family<StudentWalletAccount?, int>(
      (ref, studentId) =>
          ref.watch(userRepositoryProvider).studentWalletAccount(studentId),
    );

/// Combined summary for the student's "Wallet & payments" profile row.
final studentWalletBlockProvider = FutureProvider.autoDispose
    .family<
      ({StudentWalletAccount? wallet, StudentPaymentSummary payment}),
      int
    >((ref, studentId) async {
      final results = await Future.wait<Object?>([
        ref.watch(studentWalletAccountProvider(studentId).future),
        ref.watch(studentPaymentSummaryProvider(studentId).future),
      ]);
      return (
        wallet: results[0] as StudentWalletAccount?,
        payment: results[1] as StudentPaymentSummary,
      );
    });

/// Student groups overview (`GET /api/Student/{id}/groups-overview`).
final studentGroupsOverviewProvider = FutureProvider.autoDispose
    .family<List<StudentGroupOverviewItem>, int>(
      (ref, studentId) =>
          ref.watch(userRepositoryProvider).studentGroupsOverview(studentId),
    );

/// Student mentor comments (`GET /api/Journal/student/{id}/comments`).
final studentCommentsProvider = FutureProvider.autoDispose
    .family<List<StudentJournalComment>, int>(
      (ref, studentId) =>
          ref.watch(userRepositoryProvider).studentJournalComments(studentId),
    );

/// Student personal detail & guardians (`GET /api/Student/{id}`).
final studentDetailProvider = FutureProvider.autoDispose
    .family<StudentProfileDetail, int>(
      (ref, studentId) =>
          ref.watch(userRepositoryProvider).studentDetail(studentId),
    );
