import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/timesheet/data/timesheet_repository.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_forms.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';

/// A SuperAdmin names the branch for the holidays and the "checked" mark, and the month needs one to
/// be shown: until one is picked there is nothing to ask.
final timesheetNeedsBranchProvider = Provider<bool>(
  (ref) =>
      ref.watch(currentRoleProvider) == Role.superAdmin &&
      ref.watch(effectiveCenterIdProvider) == null,
);

/// The timesheet of the chosen month (the month stepper is the reports' one, like the salary's).
final timesheetProvider = FutureProvider.autoDispose<TimesheetMonth>((ref) {
  final month = ref.watch(reportMonthProvider);
  return ref
      .watch(timesheetRepositoryProvider)
      .month(
        year: month.year,
        month: month.month,
        centerId: ref.watch(effectiveCenterIdProvider),
      );
});

/// The Excel file of the timesheet of the month on screen.
final exportTimesheetProvider = Provider<Future<ExcelFile> Function()>(
  (ref) => () {
    final month = ref.read(reportMonthProvider);
    return ref
        .read(timesheetRepositoryProvider)
        .exportMonth(
          year: month.year,
          month: month.month,
          centerId: ref.read(effectiveCenterIdProvider),
        );
  },
);

final timesheetActionsProvider = Provider<TimesheetActions>(
  TimesheetActions.new,
);

/// What the manager does with the timesheet. Each change reloads it; the salary of the month depends
/// on it (a salary counts the worked days), so its screens reload too.
class TimesheetActions {
  TimesheetActions(this._ref);

  final Ref _ref;

  TimesheetRepository get _repository => _ref.read(timesheetRepositoryProvider);

  int? get _centerId => _ref.read(effectiveCenterIdProvider);

  /// Asks for the month again, after a change here or lessons marked on another screen.
  void reload() {
    _ref
      ..invalidate(timesheetProvider)
      ..invalidate(salaryCloseProvider);
  }

  Future<void> markDays(TimesheetMarkForm form) async {
    await _repository.markDays(form);
    reload();
  }

  Future<void> setSchedule(
    int employeeUserId,
    TimesheetScheduleForm form,
  ) async {
    await _repository.setSchedule(employeeUserId, form);
    reload();
  }

  Future<void> addHoliday(DateTime date, String name) async {
    await _repository.addHoliday(date, name, centerId: _centerId);
    reload();
  }

  Future<void> deleteHoliday(int id) async {
    await _repository.deleteHoliday(id);
    reload();
  }

  /// Marks the month of the stepper as checked, or takes the mark off.
  Future<void> setConfirmed(bool confirmed) async {
    final month = _ref.read(reportMonthProvider);
    await _repository.setConfirmed(
      confirmed: confirmed,
      year: month.year,
      month: month.month,
      centerId: _centerId,
    );
    reload();
  }
}
