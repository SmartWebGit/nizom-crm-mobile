import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';

/// What the cluster form sends to `POST /api/Cluster` and `PUT /api/Cluster` (form-data, as the
/// web's `appendToFormData`: a list goes as `subjectIds[0]`, `subjectIds[1]`...).
class ClusterForm {
  const ClusterForm({
    required this.name,
    required this.durationInMonth,
    required this.price,
    required this.status,
    this.description = '',
    this.subjectIds,
    this.image,
  });

  final String name;
  final String description;
  final int durationInMonth;
  final num price;
  final GroupStatus status;

  /// The subject menu; `null` leaves the menu as it is (an edit changes it on the card).
  final List<int>? subjectIds;

  /// The picked picture, sent as `imageFile`; `null` keeps the cluster's own (the web's field).
  final PickedFile? image;

  /// The form-data fields. [id] for an edit; [centerId] is the cluster's branch on an edit and the
  /// picked branch of a SuperAdmin on a new one (the server ignores it for Admin and Manager).
  List<MapEntry<String, String>> toFields({int? id, int? centerId}) => [
    if (id != null) MapEntry('id', '$id'),
    MapEntry('name', name.trim()),
    MapEntry('description', description.trim()),
    MapEntry('durationInMonth', '$durationInMonth'),
    MapEntry('price', '$price'),
    MapEntry('status', '${status.value}'),
    if (centerId != null) MapEntry('centerId', '$centerId'),
    for (final (index, subjectId) in (subjectIds ?? const <int>[]).indexed)
      MapEntry('subjectIds[$index]', '$subjectId'),
  ];
}

/// Limits of the cluster form.
abstract final class ClusterFormRules {
  static const nameMax = 100;
  static const descriptionMax = 500;

  /// A whole number of months, at least one.
  static int? parseDuration(String text) {
    final value = int.tryParse(text.trim());
    return value == null || value < 1 ? null : value;
  }

  /// A price of zero or more; a comma counts as the decimal point, spaces between thousands.
  static num? parsePrice(String text) {
    final value = parseAmountInput(text);
    return value == null || value < 0 ? null : value;
  }
}
