import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_member_row.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/features/students/presentation/person_menu.dart';

/// One student of the staff's "Students": avatar, name, groups under it and wallet balance when
/// visible. A tap opens the student's card, a long press what can be done at once ([showPersonMenu]).
class StudentListRow extends ConsumerWidget {
  const StudentListRow({
    super.key,
    required this.student,
    this.skeleton = false,
  });

  final StudentListItem student;

  /// The made-up row of the first-load skeleton: opens nothing.
  final bool skeleton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = [for (final group in student.groups) group.name];
    final opens = !skeleton && student.id > 0;
    final balance = student.walletBalance;
    final theme = Theme.of(context);
    final colors = context.appColors;
    return GroupMemberRow(
      id: student.id,
      name: student.fullName,
      imageUrl: student.imageUrl,
      caption: names.isEmpty ? null : names.join(' · '),
      trailing: balance == null
          ? null
          : Text(
              formatTjs(balance),
              maxLines: 1,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: balance > 0
                    ? colors.successText
                    : balance < 0
                    ? colors.errorText
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
      showChevron: opens,
      onTap: opens
          ? () => context.push(AppRoutes.studentCard(student.id))
          : null,
      onLongPress: opens
          ? () => showPersonMenu(
              context,
              ref,
              studentId: student.id,
              name: student.fullName,
              phone: student.phone,
              withCall: true,
            )
          : null,
    );
  }
}
