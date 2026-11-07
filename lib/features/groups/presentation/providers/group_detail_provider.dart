import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';

final groupDetailProvider = FutureProvider.autoDispose.family<Group, int>(
  (ref, id) => ref.watch(groupsRepositoryProvider).getById(id),
);
