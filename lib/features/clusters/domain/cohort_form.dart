import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_draft.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';

/// A new cluster group with all its subgroups in one request: `POST /api/ClusterGroup`
/// (form-data, keys as the web's `appendToFormData` writes them).
class CohortForm {
  const CohortForm({
    required this.name,
    required this.clusterId,
    required this.subgroups,
    this.description = '',
    this.startDate,
    this.endDate,
    this.image,
  });

  final String name;
  final String description;
  final int clusterId;

  /// The picked picture, sent as `image` (the web's field); `null` leaves the group without one.
  final PickedFile? image;

  /// Empty: the server starts it tomorrow.
  final DateTime? startDate;
  final DateTime? endDate;
  final List<SubgroupDraft> subgroups;

  List<MapEntry<String, String>> toFields() => [
    MapEntry('name', name.trim()),
    MapEntry('description', description.trim()),
    MapEntry('clusterId', '$clusterId'),
    if (startDate case final start?)
      MapEntry('startDate', formatApiDate(start)),
    if (endDate case final end?) MapEntry('endDate', formatApiDate(end)),
    for (final (index, subgroup) in subgroups.indexed)
      ...subgroup.toFields('subgroups[$index].'),
  ];
}

/// The cluster group's own fields: `PUT /api/ClusterGroup` (form-data). Its subgroups are changed
/// one by one.
class CohortEdit {
  const CohortEdit({
    required this.name,
    required this.status,
    this.description = '',
    this.startDate,
    this.endDate,
    this.image,
  });

  /// The picked picture, sent as `image`; `null` keeps the group's own.
  final PickedFile? image;

  final String name;
  final String description;
  final GroupStatus status;
  final DateTime? startDate;
  final DateTime? endDate;

  List<MapEntry<String, String>> toFields(int id) => [
    MapEntry('id', '$id'),
    MapEntry('name', name.trim()),
    MapEntry('description', description.trim()),
    MapEntry('status', '${status.value}'),
    if (startDate case final start?)
      MapEntry('startDate', formatApiDate(start)),
    if (endDate case final end?) MapEntry('endDate', formatApiDate(end)),
  ];
}

/// The name and the classroom of a subgroup: `PUT /api/ClusterGroup/{id}/subgroups/{subgroupId}`
/// without a schedule (`nizom-docs/api/clusters.md` §13.3), so the dates stay as they are. The main
/// teacher and the description are sent back unchanged: a missing classroom or description would be
/// cleared.
class SubgroupEdit {
  const SubgroupEdit({
    required this.name,
    required this.mainMentorId,
    this.classroomId,
    this.description = '',
    this.image,
  });

  /// The picked picture, sent as `Image` (`api/clusters.md` §13.3); `null` keeps the subgroup's own.
  final PickedFile? image;

  final String name;
  final int mainMentorId;
  final int? classroomId;
  final String description;

  List<MapEntry<String, String>> toFields({required bool confirmConflicts}) => [
    MapEntry('Name', name.trim()),
    MapEntry('MentorId', '$mainMentorId'),
    if (classroomId != null) MapEntry('ClassroomId', '$classroomId'),
    MapEntry('Description', description),
    MapEntry('ConfirmMentorConflicts', '$confirmConflicts'),
  ];
}

/// Limits of the cluster group forms.
abstract final class CohortFormRules {
  static const nameMax = 100;
  static const descriptionMax = 500;

  /// The end is after the start, when both are set.
  static bool validTerm(DateTime? start, DateTime? end) =>
      start == null || end == null || end.isAfter(start);
}
