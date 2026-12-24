import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';

part 'student_list_item.freezed.dart';
part 'student_list_item.g.dart';

/// One student of `GET /api/Student/filter` (`nizom-docs/api/students.md`, §5): a mentor gets only
/// those who study in their groups now. Only what the lists show.
@Freezed(toJson: false)
abstract class StudentListItem with _$StudentListItem {
  const factory StudentListItem({
    /// `Student.Id`; never shown.
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String fullName,
    @JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,
    @JsonKey(fromJson: nonEmptyString) String? phone,

    /// What the wallet holds; `null` for a mentor and for a student without a wallet.
    @JsonKey(fromJson: looseNum) num? walletBalance,

    /// Current course groups and cluster cohorts, in the server's order.
    @JsonKey(defaultValue: <StudentGroupLink>[])
    required List<StudentGroupLink> groups,
  }) = _StudentListItem;

  const StudentListItem._();

  factory StudentListItem.fromJson(Map<String, dynamic> json) =>
      _$StudentListItemFromJson(json);

  /// The group whose card of this student to open. A mentor's own group first (another
  /// mentor's group would refuse the roster); a cohort opens through the mentor's subgroup of
  /// it. [myGroups] not loaded: the first course group, the server still checks it.
  int? cardGroupId(List<Group>? myGroups) {
    if (myGroups == null) {
      for (final link in groups) {
        if (!link.isCluster) return link.id;
      }
      return null;
    }
    for (final link in groups) {
      for (final group in myGroups) {
        final match = link.isCluster
            ? group.clusterGroupId == link.id
            : group.id == link.id;
        if (match) return group.id;
      }
    }
    return null;
  }
}

/// `groups[]` of the list: `{ id, name, type }`, `type` is `Group` (a course group, `Group.Id`) or
/// `ClusterGroup` (a cluster cohort, `ClusterGroup.Id`).
@Freezed(toJson: false)
abstract class StudentGroupLink with _$StudentGroupLink {
  const factory StudentGroupLink({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String name,
    @JsonKey(name: 'type', fromJson: _isCluster) required bool isCluster,
  }) = _StudentGroupLink;

  factory StudentGroupLink.fromJson(Map<String, dynamic> json) =>
      _$StudentGroupLinkFromJson(json);
}

bool _isCluster(Object? type) => type == 'ClusterGroup';
