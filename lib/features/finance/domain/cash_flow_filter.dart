import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';

/// How the money was paid, as the cash desk thinks of it: cash, online (card, transfer, mobile)
/// or not given (old manual lines).
enum CashFlowMethodFilter {
  cash,
  online,
  unknown;

  /// The `paymentMethod` values of `GET /api/Transaction/report` this choice stands for.
  List<PaymentMethod> get methods => switch (this) {
    CashFlowMethodFilter.cash => const [PaymentMethod.cash],
    CashFlowMethodFilter.online => const [
      PaymentMethod.card,
      PaymentMethod.bankTransfer,
      PaymentMethod.mobile,
      PaymentMethod.other,
    ],
    CashFlowMethodFilter.unknown => const [],
  };
}

/// What the income or expenses list is narrowed to. The cashier, kind and category chips are the
/// web's; their choices come with the report ([CashFlowFilterOptions]).
class CashFlowFilter {
  const CashFlowFilter({
    this.period = FinancePeriod.thisMonth,
    this.search = '',
    this.method,
    this.cashierId,
    this.kind,
    this.category,
  });

  final FinancePeriod period;
  final String search;
  final CashFlowMethodFilter? method;

  /// `performedByUserId`.
  final int? cashierId;

  /// `typeKey` of the lines.
  final String? kind;
  final TransactionCategory? category;

  /// A chip other than the period is set ("Reset" shows).
  bool get hasChips =>
      method != null || cashierId != null || kind != null || category != null;

  CashFlowFilter copyWith({
    FinancePeriod? period,
    String? search,
    CashFlowMethodFilter? Function()? method,
    int? Function()? cashierId,
    String? Function()? kind,
    TransactionCategory? Function()? category,
  }) => CashFlowFilter(
    period: period ?? this.period,
    search: search ?? this.search,
    method: method == null ? this.method : method(),
    cashierId: cashierId == null ? this.cashierId : cashierId(),
    kind: kind == null ? this.kind : kind(),
    category: category == null ? this.category : category(),
  );

  @override
  bool operator ==(Object other) =>
      other is CashFlowFilter &&
      other.period == period &&
      other.search == search &&
      other.method == method &&
      other.cashierId == cashierId &&
      other.kind == kind &&
      other.category == category;

  @override
  int get hashCode =>
      Object.hash(period, search, method, cashierId, kind, category);
}
