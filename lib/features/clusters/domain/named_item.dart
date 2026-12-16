import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// Something to pick by name: a cluster (`GET /api/Cluster/simple`), a cluster group
/// (`GET /api/ClusterGroup/simple`) or a subject (`GET /api/Subject`).
class NamedItem {
  const NamedItem({required this.id, required this.name});

  factory NamedItem.fromJson(Map<String, dynamic> json) => NamedItem(
    id: looseInt(json['id']) ?? 0,
    name: trimmedString(json['name']),
  );

  final int id;
  final String name;
}
