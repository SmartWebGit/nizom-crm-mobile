import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';

/// The status chip of the month's people, as the web: a draft counts as "not calculated", like
/// the totals.
enum SalaryRowStatus {
  notCalculated,
  calculated,
  approved,
  paid;

  bool matches(PayrollStatus? status) => switch (this) {
    notCalculated => status == null || status == PayrollStatus.draft,
    calculated => status == PayrollStatus.calculated,
    approved => status == PayrollStatus.approved,
    paid => status == PayrollStatus.paid,
  };
}

/// Who the row is about: the web picks a teacher or an employee by name, the phone has the search
/// for that and this chip for the two kinds of people.
enum SalaryPersonKind {
  mentor,
  employee;

  bool matches(PayrollCloseRow row) => row.isMentor == (this == mentor);
}

/// The month's people narrowed by the search (part of the name, any case) and the chips; the
/// screen loads the whole month at once, so this runs on the phone, as on the web.
List<PayrollCloseRow> filterSalaryRows(
  List<PayrollCloseRow> rows, {
  String search = '',
  PayrollCloseLevel? level,
  SalaryRowStatus? status,
  SalaryPersonKind? person,
}) {
  final query = search.trim().toLowerCase();
  return [
    for (final row in rows)
      if ((query.isEmpty || row.fullName.toLowerCase().contains(query)) &&
          (level == null || row.level == level) &&
          (status == null || status.matches(row.status)) &&
          (person == null || person.matches(row)))
        row,
  ];
}
