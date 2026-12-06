import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One lesson in a list (DESIGN.md: "Сегодня", "Расписание недели"): the start time on the left,
/// the group, a muted line (room, until when), an optional badge on the right. The lesson going
/// on ([live]) is the "selected" row with its time in blue.
class LessonRow extends StatelessWidget {
  const LessonRow({
    super.key,
    required this.time,
    required this.title,
    this.subtitle,
    this.live = false,
    this.badge,
    this.onTap,
    this.showChevron,
  });

  /// `14:00`, already formatted.
  final String time;
  final String title;
  final String? subtitle;
  final bool live;

  /// "Now", "in 1 h 30", "marked · 9/10".
  final Widget? badge;

  final VoidCallback? onTap;

  /// `null`: as [AppTile] decides (a chevron only without a badge).
  final bool? showChevron;

  @override
  Widget build(BuildContext context) {
    final badge = this.badge;
    return AppTile(
      title: title,
      subtitle: subtitle,
      state: live ? TileState.selected : TileState.normal,
      onTap: onTap,
      showChevron: showChevron,
      leading: SizedBox(
        width: AppSizes.lessonTime,
        child: Text(
          time,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: live ? context.appColors.primaryText : null,
          ),
        ),
      ),
      trailing: badge == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: AppSpacing.s1),
              child: badge,
            ),
    );
  }
}
