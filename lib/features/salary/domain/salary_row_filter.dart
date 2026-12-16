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

/// The month's people narrowed by the search (part of the name, any case) and the two chips;
/// the screen loads the whole month at once, so this runs on the phone, as on the web.
List<PayrollCloseRow> filterSalaryRows(
  List<PayrollCloseRow> rows, {
  String search = '',
  PayrollCloseLevel? level,
  SalaryRowStatus? status,
}) {
  final query = search.trim().toLowerCase();
  return [
    for (final row in rows)
      if ((query.isEmpty || row.fullName.toLowerCase().contains(query)) &&
          (level == null || row.level == level) &&
          (status == null || status.matches(row.status)))
        row,
  ];
}
