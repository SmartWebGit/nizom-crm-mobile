import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';

/// One entry of a student's groups: a course group, or a cluster's group with all its subjects.
///
/// The server sends a row per subject, each with the cluster group's payment and dates. Shown one
/// by one, the same debt would stand on every subject.
class StudentGroupEntry {
  const StudentGroupEntry(this.rows);

  /// One row of a course group, a row per subject of a cluster's group; never empty.
  final List<StudentGroupOverviewItem> rows;

  /// The payment, the dates and the membership, the same in every row.
  StudentGroupOverviewItem get main => rows.first;

  bool get isCluster => main.isCluster && main.clusterGroupId != null;
}

/// The rows of `groups-overview` as entries, in the server's order: a cluster's group takes the
/// place of its first subject.
List<StudentGroupEntry> studentGroupEntries(
  List<StudentGroupOverviewItem> groups,
) {
  final entries = <List<StudentGroupOverviewItem>>[];
  final byCluster = <int, List<StudentGroupOverviewItem>>{};
  for (final group in groups) {
    final clusterId = group.isCluster ? group.clusterGroupId : null;
    if (clusterId == null) {
      entries.add([group]);
    } else if (byCluster[clusterId] case final subjects?) {
      subjects.add(group);
    } else {
      entries.add(byCluster[clusterId] = [group]);
    }
  }
  return [for (final rows in entries) StudentGroupEntry(rows)];
}
