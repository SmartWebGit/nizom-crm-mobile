import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_unpaid_mentor.dart';

part 'payroll_close.freezed.dart';
part 'payroll_close.g.dart';

/// One person's month, with a record or without one yet.
typedef SalaryPersonMonth = ({
  int? mentorId,
  int? employeeUserId,
  int month,
  int year,
});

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

/// The row drops the reasons it does not know, so the fallback is never seen.
PayrollCloseIssue _code(Object? value) =>
    PayrollCloseIssue.fromValue(value) ?? PayrollCloseIssue.stale;

List<DateTime> _days(Object? value) => [
  if (value is List)
    for (final item in value) ?parseDay(item),
];

/// One reason a row is yellow or red; [count] is the lessons or the corrections it speaks of.
@Freezed(toJson: false)
abstract class PayrollIssue with _$PayrollIssue {
  const factory PayrollIssue({
    @JsonKey(fromJson: _code) required PayrollCloseIssue code,
    @JsonKey(fromJson: PayrollCloseLevel.fromValue)
    required PayrollCloseLevel level,
    int? count,

    /// The days of the lessons nobody marked as held.
    @JsonKey(fromJson: _days) @Default(<DateTime>[]) List<DateTime> dates,
  }) = _PayrollIssue;

  factory PayrollIssue.fromJson(Map<String, dynamic> json) =>
      _$PayrollIssueFromJson(json);
}

Object? _knownIssues(Map<dynamic, dynamic> json, String key) {
  final value = json[key];
  return [
    if (value is List)
      for (final item in value)
        if (item is Map<String, dynamic> &&
            PayrollCloseIssue.fromValue(item['code']) != null)
          item,
  ];
}

PayrollStatus? _status(Object? value) =>
    value == null ? null : PayrollStatus.fromValue(value);

/// One person's month on the closing screen.
@Freezed(toJson: false)
abstract class PayrollCloseRow with _$PayrollCloseRow {
  const factory PayrollCloseRow({
    /// `null`: nothing is calculated for the month yet.
    int? recordId,
    int? mentorId,
    int? employeeUserId,
    @JsonKey(fromJson: trimmedString) required String fullName,
    @JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,

    /// `null`: no record yet.
    @JsonKey(fromJson: _status) PayrollStatus? status,
    @JsonKey(fromJson: PayrollCloseLevel.fromValue)
    required PayrollCloseLevel level,
    @JsonKey(fromJson: PayrollCloseAction.fromValue)
    required PayrollCloseAction nextAction,
    @Default(0) num grossAmount,
    @Default(0) num netAmount,

    /// [netAmount] in whole somoni (see `PayrollRecord.roundedNetAmount`).
    num? roundedNetAmount,
    @JsonKey(readValue: _knownIssues)
    @Default(<PayrollIssue>[])
    List<PayrollIssue> issues,
  }) = _PayrollCloseRow;

  const PayrollCloseRow._();

  factory PayrollCloseRow.fromJson(Map<String, dynamic> json) =>
      _$PayrollCloseRowFromJson(json);

  bool get isMentor => mentorId != null;

  /// The key of this person's month, the same as of their card.
  SalaryPersonMonth personMonth({required int month, required int year}) => (
    mentorId: mentorId,
    employeeUserId: employeeUserId,
    month: month,
    year: year,
  );

  /// A month closed for changes: approved or paid.
  bool get isLocked =>
      status == PayrollStatus.approved || status == PayrollStatus.paid;

  bool get isStale =>
      issues.any((issue) => issue.code == PayrollCloseIssue.stale);

  /// There is a draft (an advance before the calculation) or nothing at all.
  bool get isNotCalculated => status == null || status == PayrollStatus.draft;

  /// Past lessons nobody marked as held: nothing is paid for them.
  int get unconfirmedLessonCount => issues
      .where((issue) => issue.code == PayrollCloseIssue.unconfirmedLessons)
      .fold(0, (sum, issue) => sum + (issue.count ?? 0));
}

/// The month's totals of the closing screen.
@Freezed(toJson: false)
abstract class PayrollCloseTotals with _$PayrollCloseTotals {
  const factory PayrollCloseTotals({
    @Default(0) int staffCount,
    @Default(0) int notCalculatedCount,
    @Default(0) int calculatedCount,
    @Default(0) int approvedCount,
    @Default(0) int paidCount,

    /// To be approved.
    @Default(0) num calculatedNetAmount,

    /// Left to pay.
    @Default(0) num approvedNetAmount,
    @Default(0) num paidNetAmount,
    @Default(0) num totalNetAmount,

    /// The sum of the calculated rows' `roundedNetAmount`; `null` from an older server.
    num? calculatedRoundedNetAmount,
  }) = _PayrollCloseTotals;

  factory PayrollCloseTotals.fromJson(Map<String, dynamic> json) =>
      _$PayrollCloseTotalsFromJson(json);
}

/// `GET /api/Payroll/month-close`: the month of a center, person by person.
@Freezed(toJson: false)
abstract class PayrollMonthClose with _$PayrollMonthClose {
  const factory PayrollMonthClose({
    /// Everyone of the month is paid (`false` for a month without people).
    @Default(false) bool isClosed,
    @Default(PayrollCloseTotals()) PayrollCloseTotals totals,
    @JsonKey(readValue: objectList)
    @Default(<PayrollCloseRow>[])
    List<PayrollCloseRow> rows,
    @JsonKey(readValue: objectList)
    @Default(<PayrollUnpaidMentor>[])
    List<PayrollUnpaidMentor> mentorsWithoutContract,
  }) = _PayrollMonthClose;

  factory PayrollMonthClose.fromJson(Map<String, dynamic> json) =>
      _$PayrollMonthCloseFromJson(json);
}
