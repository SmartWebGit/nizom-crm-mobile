import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A student's discount in a cluster group (`GetStudentClusterGroupDiscountDto`,
/// `nizom-docs/api/discounts.md`): so many somoni off each month, for the whole package of
/// subjects. [id] changes every time the amount is changed.
class CohortDiscount {
  const CohortDiscount({required this.id, required this.amount});

  factory CohortDiscount.fromJson(Map<String, dynamic> json) => CohortDiscount(
    id: looseInt(json['id']) ?? 0,
    amount: looseNum(json['discountAmount']) ?? 0,
  );

  final int id;
  final num amount;
}
