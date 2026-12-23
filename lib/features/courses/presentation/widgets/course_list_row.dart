import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/course_caption.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_thumb.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One course of the list: the name, the price a month and the months under it, and a badge when
/// the course is not active (an active one is the usual case and says nothing). A tap opens the
/// card.
class CourseListRow extends StatelessWidget {
  const CourseListRow({super.key, required this.course, this.skeleton = false});

  final Course course;

  /// The made-up row of the first-load skeleton: opens nothing.
  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = course.status;
    return AppTile(
      title: course.name,
      subtitle: courseCaption(l10n, course),
      leading: CoverThumb(
        imageUrl: course.imageUrl,
        icon: LucideIcons.graduationCap,
      ),
      bottom: status == null || status == GroupStatus.active
          ? null
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(label: status.label(l10n), tone: status.tone),
            ),
      onTap: skeleton || course.id <= 0
          ? null
          : () => context.push(AppRoutes.courseCard(course.id)),
    );
  }
}
