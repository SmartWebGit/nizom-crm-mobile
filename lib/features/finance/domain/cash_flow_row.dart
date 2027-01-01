import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';

part 'cash_flow_row.freezed.dart';
part 'cash_flow_row.g.dart';

/// Whose card a line of money leads to (`recipientType`).
enum CashRecipientType {
  student,
  mentor,
  employee;

  static CashRecipientType? fromKey(Object? value) => switch (value) {
    'Student' => student,
    'Mentor' => mentor,
    'Employee' => employee,
    _ => null,
  };
}

/// One movement of the branch's money in the income or expenses report (`GetAccountLogDto` of
/// `GET /api/Transaction/report` and `daily-report`, `nizom-docs/api/finance-daily-report.md`):
/// a student's top-up or refund, a manual income or expense, a salary.
@Freezed(toJson: false)
abstract class CashFlowRow with _$CashFlowRow {
  const factory CashFlowRow({
    /// The id in its own table: a wallet line and a manual transaction may share one.
    @JsonKey(defaultValue: 0) required int id,
    int? studentId,

    /// A student's, a mentor's or an employee's name, or the text of a manual line; `null` for a
    /// manual line without a description (its category names it then).
    @JsonKey(fromJson: nonEmptyString) String? fullName,
    @JsonKey(fromJson: nonEmptyString) String? accountCode,

    /// Signed: an expense comes negative, a cancellation of an income too.
    @JsonKey(defaultValue: 0) required num amount,

    /// The stable kind of the line (`TopUp`, `ManualExpense`, `Salary`…); the server's `type` is
    /// only its caption.
    @JsonKey(defaultValue: '') required String typeKey,
    @JsonKey(fromJson: nonEmptyString) String? type,
    @JsonKey(fromJson: nonEmptyString) String? note,
    @JsonKey(fromJson: parseDate) DateTime? createdAt,

    /// `false`: the line has only a day (a manual transaction), its time is not shown.
    @JsonKey(defaultValue: true) required bool hasTime,
    @JsonKey(fromJson: TransactionCategory.fromValue)
    TransactionCategory? category,
    int? performedByUserId,
    @JsonKey(fromJson: nonEmptyString) String? performedByName,
    @JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,
    @JsonKey(defaultValue: false) required bool isReversed,

    /// Only on a cancellation: the id of the operation it cancelled.
    int? reversesTransactionId,
    @JsonKey(fromJson: nonEmptyString) String? reversalReason,
    @JsonKey(fromJson: nonEmptyString) String? receiptCode,

    /// Who paid or got the money; both `null` for a manual line and when the server cannot tell.
    @JsonKey(fromJson: CashRecipientType.fromKey)
    CashRecipientType? recipientType,
    int? recipientId,

    /// The student's groups and cohorts now: not what the money was for, a top-up goes to the
    /// wallet.
    @JsonKey(readValue: objectList)
    @Default(<StudentGroupLink>[])
    List<StudentGroupLink> groups,

    /// The record whose history this line has: lines come from several tables, so [id] is not it.
    @JsonKey(fromJson: nonEmptyString) String? auditEntityType,
    int? auditEntityId,
  }) = _CashFlowRow;

  const CashFlowRow._();

  factory CashFlowRow.fromJson(Map<String, dynamic> json) =>
      _$CashFlowRowFromJson(json);

  /// This line cancels another one (its sum has the opposite sign). Lines older than 2026-11-27
  /// may lack [reversesTransactionId]: their `AntiGravity…` kind says it then, as on the web.
  bool get isReversal =>
      reversesTransactionId != null || operation == WalletOperation.reversal;

  /// A line of a student's wallet: the only kind the cash desk can cancel.
  bool get isWalletLine => studentId != null;

  /// The kind of a wallet line; [WalletOperation.other] for a manual or salary line.
  WalletOperation get operation => WalletOperation.fromKey(typeKey);

  /// May be cancelled from the phone: a student's operation not cancelled yet, not itself a
  /// cancellation, and not a discount/balance-clamp row (`nizom-docs/api/wallet.md` §3).
  bool get canBeReversed =>
      isWalletLine && !isReversed && !isReversal && operation.canBeReversed;

  /// Whose card the line leads to: the student whose wallet it moved, else who got the money.
  ({CashRecipientType type, int id})? get recipient {
    final student = studentId;
    if (student != null) return (type: CashRecipientType.student, id: student);
    final type = recipientType;
    final id = recipientId;
    return type == null || id == null ? null : (type: type, id: id);
  }

  /// Who made it; `null` for an automatic line (the server then says "System").
  String? get cashierName => performedByUserId == null ? null : performedByName;
}
