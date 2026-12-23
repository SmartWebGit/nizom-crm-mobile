import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A cluster: the program a cluster group studies by, with its price, its length and the menu of
/// subjects its groups pick from. `GET /api/Cluster/filter` and `GET /api/Cluster/{id}`, the shape
/// of `Cluster` in the web's `types/cluster.ts`.
class Cluster {
  const Cluster({
    required this.id,
    required this.name,
    required this.durationInMonth,
    required this.price,
    required this.centerId,
    this.description,
    this.status,
    this.imageUrl,
    this.subjects = const [],
  });

  factory Cluster.fromJson(Map<String, dynamic> json) => Cluster(
    id: looseInt(json['id']) ?? 0,
    name: trimmedString(json['name']),
    description: nonEmptyString(json['description']),
    durationInMonth: looseInt(json['durationInMonth']) ?? 0,
    price: looseNum(json['price']) ?? 0,
    status: GroupStatus.fromValue(json['status']),
    imageUrl: fileUrl(json['imagePath']),
    centerId: looseInt(json['centerId']) ?? 0,
    subjects: [
      for (final item in (objectList(json, 'subjects') as List?) ?? const [])
        if (item is Map<String, dynamic>) ClusterSubject.fromJson(item),
    ],
  );

  final int id;
  final String name;
  final String? description;

  /// How many months the program lasts.
  final int durationInMonth;

  /// The monthly price of the whole program, in TJS.
  final num price;
  final GroupStatus? status;
  final String? imageUrl;
  final int centerId;
  final List<ClusterSubject> subjects;
}

/// One subject of a cluster's menu.
class ClusterSubject {
  const ClusterSubject({
    required this.subjectId,
    required this.subjectName,
    this.hasGroup = false,
  });

  factory ClusterSubject.fromJson(Map<String, dynamic> json) => ClusterSubject(
    subjectId: looseInt(json['subjectId']) ?? 0,
    subjectName: trimmedString(json['subjectName']),
    hasGroup: json['hasGroup'] == true,
  );

  final int subjectId;
  final String subjectName;

  /// A working group already studies it: it cannot leave the menu until that group goes.
  final bool hasGroup;
}
