import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/my_groups_provider.dart';

/// The ids of the groups the mentor may open: as the main teacher, one of the team or a substitute.
/// The server decides, so a substitute is not locked out by a comparison of names.
///
/// Not loaded (or failed): the screens lock nothing, the server still checks every group.
final myGroupIdsProvider = FutureProvider.autoDispose<Set<int>>((ref) async {
  final groups = await ref.watch(myGroupsProvider.future);
  return {for (final group in groups) group.id};
});
