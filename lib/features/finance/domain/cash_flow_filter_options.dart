import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';

/// Who ran an operation: a choice of the "Cashier" chip.
typedef CashierOption = ({int id, String name});

/// A kind of line (`typeKey`) with the server's caption, which the app replaces by its own
/// words when it knows the key.
typedef CashKindOption = ({String key, String label});

/// What the chips of the income or expenses list can offer: the values met in the period's lines
/// (`filterOptions` of `GET /Transaction/report`, `api/finance-daily-report.md`), not narrowed by
/// the search or the other chips.
class CashFlowFilterOptions {
  const CashFlowFilterOptions({
    this.cashiers = const [],
    this.kinds = const [],
    this.categories = const [],
  });

  /// Reads `filterOptions` of the report's `data`; missing parts are empty lists.
  factory CashFlowFilterOptions.fromJson(Map<String, dynamic> data) {
    final options = data['filterOptions'];
    if (options is! Map<String, dynamic>) return const CashFlowFilterOptions();
    List<Map<String, dynamic>> items(String key) => [
      if (options[key] case final List<Object?> list)
        for (final item in list)
          if (item is Map<String, dynamic>) item,
    ];
    return CashFlowFilterOptions(
      cashiers: [
        for (final item in items('cashiers'))
          if (item['id'] case final int id)
            (id: id, name: '${item['name'] ?? ''}'.trim()),
      ],
      kinds: [
        for (final item in items('kinds'))
          if (item['key'] case final String key when key.isNotEmpty)
            (key: key, label: '${item['label'] ?? ''}'.trim()),
      ],
      categories: [
        for (final item in items('categories'))
          ?TransactionCategory.fromValue(item['category']),
      ],
    );
  }

  final List<CashierOption> cashiers;
  final List<CashKindOption> kinds;
  final List<TransactionCategory> categories;
}
