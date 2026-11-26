import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/data/student_group_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';

/// The students of the group, by group id.
final groupStudentsProvider = FutureProvider.autoDispose
    .family<List<GroupStudent>, int>(
      (ref, groupId) =>
          ref.watch(studentGroupRepositoryProvider).getGroupStudents(groupId),
    );

/// The students who left the group, by group id.
final groupLeftStudentsProvider = FutureProvider.autoDispose
    .family<List<LeftGroupStudent>, int>(
      (ref, groupId) =>
          ref.watch(studentGroupRepositoryProvider).getLeftStudents(groupId),
    );
