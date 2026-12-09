import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';

/// Every group the signed-in mentor (or student) may open, course groups and cluster subgroups:
/// as the main teacher, one of the team or a substitute. The server decides.
final myGroupsProvider = FutureProvider.autoDispose<List<Group>>(
  (ref) => ref.watch(groupsRepositoryProvider).getMy(),
);
