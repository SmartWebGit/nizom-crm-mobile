import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A group of the course on its card: the name, the teacher and the students under it, the status
/// badge; a tap opens the group.
class CourseGroupRow extends StatelessWidget {
  const CourseGroupRow({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = group.status;
    final mentor = group.mentor.fullName;
    return AppTile(
      title: group.name,
      subtitle: [
        if (mentor.isNotEmpty) mentor,
        l10n.studentsCount(group.currentStudentsCount),
      ].join(' · '),
      bottom: status == null
          ? null
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(
                label: status.groupLabel(l10n),
                tone: status.tone,
              ),
            ),
      onTap: () => context.push('${AppRoutes.groups}/${group.id}'),
    );
  }
}
