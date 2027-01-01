import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One classroom of the list: the name, the seats and what is in it under it, and a badge when it
/// is closed for new groups. A tap opens the card with the day's schedule.
class ClassroomListRow extends StatelessWidget {
  const ClassroomListRow({
    super.key,
    required this.classroom,
    this.showBranch = false,
    this.skeleton = false,
  });

  final Classroom classroom;

  /// Only shown when the list mixes several branches (Super Admin with no branch filter).
  final bool showBranch;

  /// The made-up row of the first-load skeleton: opens nothing.
  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final capacity = classroom.capacity;
    final subtitle = [
      if (capacity != null) l10n.classroomsSeats(capacity),
      ?classroom.description,
      if (showBranch) ?classroom.centerName,
    ].join(' · ');
    return AppTile(
      title: classroom.name,
      subtitle: subtitle.isEmpty ? null : subtitle,
      bottom: classroom.isActive
          ? null
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(label: l10n.classroomsInactive),
            ),
      onTap: skeleton || classroom.id <= 0
          ? null
          : () => context.push(AppRoutes.classroomCard(classroom.id)),
    );
  }
}
