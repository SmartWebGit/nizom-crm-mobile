import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/my_groups_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_member_row.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';

/// One student of "My students": avatar, name and the groups under it. Tapping opens the
/// student's card in one of the mentor's groups; with no such group the row is only read. If the
/// groups failed to load, the first course group is tried (the server still checks it).
class MyStudentRow extends ConsumerWidget {
  const MyStudentRow({super.key, required this.student, this.skeleton = false});

  final StudentListItem student;

  /// The made-up row of the first-load skeleton: asks nothing, opens nothing.
  final bool skeleton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myGroups = ref.watch(myGroupsProvider);
    // While the mentor's groups load, the row waits: a guess could open another mentor's group.
    final groupId = skeleton || myGroups.isLoading
        ? null
        : student.cardGroupId(myGroups.value);
    final names = [for (final group in student.groups) group.name];

    return GroupMemberRow(
      id: student.id,
      name: student.fullName,
      imageUrl: student.imageUrl,
      caption: names.isEmpty ? null : names.join(' · '),
      onTap: groupId == null
          ? null
          : () => context.push(AppRoutes.groupStudent(groupId, student.id)),
    );
  }
}
