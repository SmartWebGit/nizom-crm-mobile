import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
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

/// What the income or expenses list is narrowed to.
class CashFlowFilter {
  const CashFlowFilter({
    this.period = FinancePeriod.thisMonth,
    this.search = '',
    this.method,
  });

  final FinancePeriod period;
  final String search;
  final CashFlowMethodFilter? method;

  CashFlowFilter copyWith({
    FinancePeriod? period,
    String? search,
    CashFlowMethodFilter? Function()? method,
  }) => CashFlowFilter(
    period: period ?? this.period,
    search: search ?? this.search,
    method: method == null ? this.method : method(),
  );

  @override
  bool operator ==(Object other) =>
      other is CashFlowFilter &&
      other.period == period &&
      other.search == search &&
      other.method == method;

  @override
  int get hashCode => Object.hash(period, search, method);
}
