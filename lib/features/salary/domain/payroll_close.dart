import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// How far a person's month is from being closed (`PayrollCloseLevel`): green, yellow, red.
enum PayrollCloseLevel {
  ready,
  attention,
  blocked;

  static PayrollCloseLevel fromValue(Object? value) => switch (value) {
    2 => blocked,
    1 => attention,
    _ => ready,
  };
}

/// The button to show on a person's row (`PayrollCloseAction`).
enum PayrollCloseAction {
  calculate,
  approve,
  pay,
  none;

  static PayrollCloseAction fromValue(Object? value) => switch (value) {
    0 => calculate,
    1 => approve,
    2 => pay,
    _ => none,
  };
}

/// Why a row is not green (`PayrollCloseIssue`, `nizom-docs/api/payroll-month-close.md`). The
/// screen decides by the code and writes its own text: the server's `message` is Russian only.
enum PayrollCloseIssue {
  notCalculated(0),
  negativeNet(1),
  stale(2),
  correctionWarnings(3),
  unconfirmedLessons(4),
  zeroNet(5);

  const PayrollCloseIssue(this.value);

  final int value;

  /// `null` for a code of a newer server: that reason is not shown.
  static PayrollCloseIssue? fromValue(Object? value) {
    for (final issue in values) {
      if (issue.value == value) return issue;
    }
    return null;
  }
}

/// One reason a row is yellow or red; [count] is the lessons or the corrections it speaks of.
class PayrollIssue {
  const PayrollIssue({required this.code, required this.level, this.count});

  final PayrollCloseIssue code;
  final PayrollCloseLevel level;
  final int? count;
}

/// One person's month on the closing screen.
class PayrollCloseRow {
  const PayrollCloseRow({
    required this.recordId,
    required this.mentorId,
    required this.employeeUserId,
    required this.fullName,
    required this.imageUrl,
    required this.status,
    required this.level,
    required this.nextAction,
    required this.grossAmount,
    required this.netAmount,
    this.roundedNetAmount,
    required this.issues,
  });

  factory PayrollCloseRow.fromJson(Map<String, dynamic> json) {
    final issues = json['issues'];
    return PayrollCloseRow(
      recordId: looseInt(json['recordId']),
      mentorId: looseInt(json['mentorId']),
      employeeUserId: looseInt(json['employeeUserId']),
      fullName: trimmedString(json['fullName']),
      imageUrl: fileUrl(json['imagePath']),
      status: json['status'] == null
          ? null
          : PayrollStatus.fromValue(json['status']),
      level: PayrollCloseLevel.fromValue(json['level']),
      nextAction: PayrollCloseAction.fromValue(json['nextAction']),
      grossAmount: looseNum(json['grossAmount']) ?? 0,
      netAmount: looseNum(json['netAmount']) ?? 0,
      roundedNetAmount: looseNum(json['roundedNetAmount']),
      issues: [
        if (issues is List)
          for (final item in issues)
            if (item is Map<String, dynamic>)
              if (PayrollCloseIssue.fromValue(item['code']) case final code?)
                PayrollIssue(
                  code: code,
                  level: PayrollCloseLevel.fromValue(item['level']),
                  count: looseInt(item['count']),
                ),
      ],
    );
  }

  /// `null`: nothing is calculated for the month yet.
  final int? recordId;
  final int? mentorId;
  final int? employeeUserId;
  final String fullName;
  final String? imageUrl;

  /// `null`: no record yet.
  final PayrollStatus? status;
  final PayrollCloseLevel level;
  final PayrollCloseAction nextAction;
  final num grossAmount;
  final num netAmount;

  /// [netAmount] in whole somoni (see `PayrollRecord.roundedNetAmount`).
  final num? roundedNetAmount;
  final List<PayrollIssue> issues;

  bool get isMentor => mentorId != null;
}

/// A teacher who held lessons in the center's groups without a contract that day.
class PayrollMentorWithoutContract {
  const PayrollMentorWithoutContract({
    required this.mentorId,
    required this.fullName,
    required this.lessonCount,
  });

  factory PayrollMentorWithoutContract.fromJson(Map<String, dynamic> json) =>
      PayrollMentorWithoutContract(
        mentorId: looseInt(json['mentorId']) ?? 0,
        fullName: trimmedString(json['fullName']),
        lessonCount: looseInt(json['lessonCount']) ?? 0,
      );

  final int mentorId;
  final String fullName;
  final int lessonCount;
}

/// The month's totals of the closing screen.
class PayrollCloseTotals {
  const PayrollCloseTotals({
    required this.staffCount,
    required this.notCalculatedCount,
    required this.calculatedCount,
    required this.approvedCount,
    required this.paidCount,
    required this.calculatedNetAmount,
    required this.approvedNetAmount,
    required this.paidNetAmount,
    required this.totalNetAmount,
    this.calculatedRoundedNetAmount,
  });

  factory PayrollCloseTotals.fromJson(Map<String, dynamic> json) =>
      PayrollCloseTotals(
        staffCount: looseInt(json['staffCount']) ?? 0,
        notCalculatedCount: looseInt(json['notCalculatedCount']) ?? 0,
        calculatedCount: looseInt(json['calculatedCount']) ?? 0,
        approvedCount: looseInt(json['approvedCount']) ?? 0,
        paidCount: looseInt(json['paidCount']) ?? 0,
        calculatedNetAmount: looseNum(json['calculatedNetAmount']) ?? 0,
        approvedNetAmount: looseNum(json['approvedNetAmount']) ?? 0,
        paidNetAmount: looseNum(json['paidNetAmount']) ?? 0,
        totalNetAmount: looseNum(json['totalNetAmount']) ?? 0,
        calculatedRoundedNetAmount: looseNum(
          json['calculatedRoundedNetAmount'],
        ),
      );

  final int staffCount;
  final int notCalculatedCount;
  final int calculatedCount;
  final int approvedCount;
  final int paidCount;

  /// To be approved.
  final num calculatedNetAmount;

  /// Left to pay.
  final num approvedNetAmount;
  final num paidNetAmount;
  final num totalNetAmount;

  /// The sum of the calculated rows' `roundedNetAmount`; `null` from an older server.
  final num? calculatedRoundedNetAmount;
}

/// `GET /api/Payroll/month-close`: the month of a center, person by person.
class PayrollMonthClose {
  const PayrollMonthClose({
    required this.isClosed,
    required this.totals,
    required this.rows,
    required this.mentorsWithoutContract,
  });

  factory PayrollMonthClose.fromJson(Map<String, dynamic> json) {
    final rows = json['rows'];
    final without = json['mentorsWithoutContract'];
    return PayrollMonthClose(
      isClosed: json['isClosed'] == true,
      totals: PayrollCloseTotals.fromJson(
        jsonObject(json['totals']) ?? const {},
      ),
      rows: [
        if (rows is List)
          for (final row in rows)
            if (row is Map<String, dynamic>) PayrollCloseRow.fromJson(row),
      ],
      mentorsWithoutContract: [
        if (without is List)
          for (final item in without)
            if (item is Map<String, dynamic>)
              PayrollMentorWithoutContract.fromJson(item),
      ],
    );
  }

  final bool isClosed;
  final PayrollCloseTotals totals;
  final List<PayrollCloseRow> rows;
  final List<PayrollMentorWithoutContract> mentorsWithoutContract;

  /// The ids of the rows in [status], for a bulk action.
  List<int> recordIds(PayrollStatus status) => [
    for (final row in rows)
      if (row.recordId != null && row.status == status) row.recordId!,
  ];
}

/// The answer of `approve-bulk` and `pay-bulk`: how many went through, and each refusal's reason.
class PayrollBulkResult {
  const PayrollBulkResult({
    required this.requested,
    required this.succeeded,
    required this.failures,
  });

  factory PayrollBulkResult.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return PayrollBulkResult(
      requested: looseInt(json['requested']) ?? 0,
      succeeded: looseInt(json['succeeded']) ?? 0,
      failures: [
        if (items is List)
          for (final item in items)
            if (item is Map<String, dynamic> && item['success'] != true)
              (
                name: trimmedString(item['fullName']),
                message: nonEmptyString(item['message']),
              ),
      ],
    );
  }

  final int requested;
  final int succeeded;

  /// Who did not go through and why (the server's own words).
  final List<({String name, String? message})> failures;

  int get failed => requested - succeeded;
}
