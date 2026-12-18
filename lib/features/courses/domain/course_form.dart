import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';

/// What the course form sends (`POST` and `PUT /api/Course`, `multipart/form-data`). The picture
/// of the course goes as `ImageFile` only when one was picked: without it the server keeps the
/// one it has.
class CourseForm {
  const CourseForm({
    required this.name,
    required this.description,
    required this.durationInMonth,
    required this.price,
    required this.status,
    this.image,
  });

  final String name;
  final String description;
  final int durationInMonth;
  final num price;
  final GroupStatus status;

  /// The picked picture; `null` keeps the course's own.
  final PickedFile? image;

  /// The form fields. An edit carries the course [id] and its [centerId] (the server answers 403
  /// to an Admin or a Manager without it); a SuperAdmin's new course names its branch too.
  List<MapEntry<String, String>> toFields({int? id, int? centerId}) => [
    if (id != null) MapEntry('Id', '$id'),
    MapEntry('CourseName', name.trim()),
    MapEntry('Description', description.trim()),
    MapEntry('DurationInMonth', '$durationInMonth'),
    MapEntry('Price', '$price'),
    MapEntry('Status', '${status.value}'),
    if (centerId != null) MapEntry('CenterId', '$centerId'),
  ];
}

/// What the course form checks before sending. The server checks nothing in the name, so the app
/// asks for one; the months and the price must be numbers, as on the web.
abstract final class CourseFormRules {
  static const nameMax = 100;
  static const descriptionMax = 1000;
  static const durationMax = 60;
  static const priceMax = 10000000;

  static bool validName(String raw) {
    final name = raw.trim();
    return name.isNotEmpty && name.length <= nameMax;
  }

  /// Whole months, 1 to [durationMax]; `null` for anything else.
  static int? parseDuration(String raw) {
    final months = int.tryParse(raw.trim());
    if (months == null || months < 1 || months > durationMax) return null;
    return months;
  }

  /// A price typed with a comma or a dot, spaces allowed; 0 is a free course. `null` for anything
  /// else.
  static num? parsePrice(String raw) {
    final price = parseAmountInput(raw);
    if (price == null || price < 0 || price > priceMax) return null;
    return price;
  }
}
