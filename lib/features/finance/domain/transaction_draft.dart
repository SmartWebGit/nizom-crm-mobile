import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

/// A manual income or expense as the person filled it in, for `POST /api/Transaction`
/// (`nizom-docs/api/transactions.md`). It can be neither edited nor deleted afterwards.
class TransactionDraft {
  const TransactionDraft({
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    required this.method,
    this.description = '',
    this.notes = '',
    this.reference = '',
  });

  final CashFlowType type;
  final TransactionCategory category;
  final num amount;

  /// The day of the operation: the server keeps only the date.
  final DateTime date;

  /// Always sent: without one the money lands in "method not given".
  final PaymentMethod method;
  final String description;
  final String notes;
  final String reference;

  static const int maxTextLength = 1000;
  static const int maxReferenceLength = 200;

  /// Enums go as numbers: the server takes no strings here. [centerId] only for a SuperAdmin.
  Map<String, Object?> toJson({int? centerId}) => {
    'type': type.value,
    'category': category.value,
    'amount': amount,
    'transactionDate': formatApiDate(date),
    'paymentMethod': method.value,
    if (description.isNotEmpty) 'description': description,
    if (notes.isNotEmpty) 'notes': notes,
    if (reference.isNotEmpty) 'reference': reference,
    'centerId': ?centerId,
  };
}
