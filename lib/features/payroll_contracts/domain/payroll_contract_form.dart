import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';

/// Whose contract it is: a teacher or an employee (their login id). Exactly one is set.
class PayrollSubject {
  const PayrollSubject.mentor(int this.mentorId) : employeeUserId = null;
  const PayrollSubject.employee(int this.employeeUserId) : mentorId = null;

  final int? mentorId;
  final int? employeeUserId;

  bool get isEmployee => employeeUserId != null;

  /// The kinds this person's contract may hold.
  List<PayrollComponentKind> get kinds => [
    for (final kind in PayrollComponentKind.values)
      if (!isEmployee || kind.forEmployee) kind,
  ];

  @override
  bool operator ==(Object other) =>
      other is PayrollSubject &&
      other.mentorId == mentorId &&
      other.employeeUserId == employeeUserId;

  @override
  int get hashCode => Object.hash(mentorId, employeeUserId);
}

/// A contract version as `POST /api/PayrollContract` and `PUT /api/PayrollContract/{id}` take it.
class PayrollContractForm {
  const PayrollContractForm({
    required this.effectiveFrom,
    this.effectiveTo,
    required this.components,
    this.description = '',
  });

  final DateTime effectiveFrom;

  /// `null`: no end.
  final DateTime? effectiveTo;
  final List<PayrollComponent> components;
  final String description;

  /// The body of a new version for [subject]; an edit leaves the person out.
  Map<String, Object?> toJson({PayrollSubject? subject}) => {
    'mentorId': ?subject?.mentorId,
    'employeeUserId': ?subject?.employeeUserId,
    'effectiveFrom': formatApiDate(effectiveFrom),
    'effectiveTo': effectiveTo == null ? null : formatApiDate(effectiveTo!),
    'components': [for (final item in components) item.toJson()],
    if (description.trim().isNotEmpty) 'description': description.trim(),
  };
}

/// What the form checks before sending: the server's rules of §1 and §3.
abstract final class PayrollContractRules {
  static const rateMax = 10000000.0;
  static const descriptionMax = 1000;

  /// A rate typed with a comma or a dot, spaces between thousands; `null` for anything else.
  static double? parseRate(String raw) => parseAmountInput(raw)?.toDouble();

  /// A rate the server takes for [kind]: above 0, up to 10 000 000, a share up to 100.
  static bool validRate(PayrollComponentKind kind, String raw) {
    final rate = parseRate(raw);
    if (rate == null || rate <= 0) return false;
    return rate <= (kind.isPercent ? 100 : rateMax);
  }

  /// The end must not come before the start.
  static bool validPeriod(DateTime from, DateTime? to) =>
      to == null || !to.isBefore(from);
}
