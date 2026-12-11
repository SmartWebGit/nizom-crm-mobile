import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_member_row.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';

/// One student of the staff's "Students": avatar, name and the groups under it; a tap opens the
/// student's card.
class StudentListRow extends StatelessWidget {
  const StudentListRow({
    super.key,
    required this.student,
    this.skeleton = false,
  });

  final StudentListItem student;

  /// The made-up row of the first-load skeleton: opens nothing.
  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final names = [for (final group in student.groups) group.name];
    return GroupMemberRow(
      id: student.id,
      name: student.fullName,
      imageUrl: student.imageUrl,
      caption: names.isEmpty ? null : names.join(' · '),
      onTap: skeleton || student.id <= 0
          ? null
          : () => context.push(AppRoutes.studentCard(student.id)),
    );
  }
}
