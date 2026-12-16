import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// One kind of notification and whether the branch gets it (`GET /api/notifications/settings`).
/// [name] and [categoryName] come in the app's language (`Accept-Language`).
class NotificationSetting {
  const NotificationSetting({
    required this.type,
    required this.name,
    required this.category,
    required this.categoryName,
    required this.mandatory,
    required this.isEnabled,
  });

  factory NotificationSetting.fromJson(Map<String, dynamic> json) {
    final type = trimmedString(json['type']);
    final category = trimmedString(json['category']);
    return NotificationSetting(
      type: type,
      name: nonEmptyString(json['name']) ?? type,
      category: category,
      categoryName: nonEmptyString(json['categoryName']) ?? category,
      mandatory: json['mandatory'] == true,
      isEnabled: json['isEnabled'] != false,
    );
  }

  /// The kind's key in the API (`TaskAssigned`): the path of the switch.
  final String type;
  final String name;
  final String category;
  final String categoryName;

  /// Cash control and the branch's subscription: always on.
  final bool mandatory;
  final bool isEnabled;
}
