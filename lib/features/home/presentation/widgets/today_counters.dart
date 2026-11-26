import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// Three small plates under the header: lessons today, unmarked (an "attention" plate when there
/// are any), active groups. The canvas has a rating here; the API has none (`averageRating` is
/// always null), so the third plate is the groups.
class TodayCounters extends StatelessWidget {
  const TodayCounters({super.key, required this.today});

  final MentorToday today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return Row(
      children: [
        Expanded(
          child: _Plate(
            icon: Icons.event_note_rounded,
            iconFace: colors.primaryFill,
            iconEdge: colors.primaryEdge,
            iconColor: colors.onSuccess,
            label: l10n.todayLessonsCount(today.lessons.length),
          ),
        ),
        const SizedBox(width: AppSpacing.s1h),
        Expanded(
          child: _Plate(
            icon: Icons.priority_high_rounded,
            iconFace: colors.warningFill,
            iconEdge: colors.warningEdge,
            iconColor: colors.onWarning,
            label: l10n.todayUnmarkedCount(today.unmarkedCount),
            state: today.unmarkedCount > 0
                ? TileState.attention
                : TileState.normal,
          ),
        ),
        const SizedBox(width: AppSpacing.s1h),
        Expanded(
          child: _Plate(
            icon: Icons.groups_rounded,
            iconFace: colors.successFill,
            iconEdge: colors.successEdge,
            iconColor: colors.onSuccess,
            label: l10n.todayGroupsCount(today.activeGroups),
          ),
        ),
      ],
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate({
    required this.icon,
    required this.iconFace,
    required this.iconEdge,
    required this.iconColor,
    required this.label,
    this.state = TileState.normal,
  });

  final IconData icon;
  final Color iconFace;
  final Color iconEdge;
  final Color iconColor;
  final String label;
  final TileState state;

  @override
  Widget build(BuildContext context) {
    final tile = context.appColors.tile(state);
    return EdgePressable(
      onTap: null,
      face: tile.fill,
      edge: tile.edge,
      border: tile.border,
      semanticsButton: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s2),
        child: Row(
          children: [
            EdgePressable(
              onTap: null,
              face: iconFace,
              edge: iconEdge,
              borderRadius: AppRadius.smBorder,
              semanticsButton: false,
              child: SizedBox.square(
                dimension: 26,
                child: Icon(icon, size: 16, color: iconColor),
              ),
            ),
            const SizedBox(width: AppSpacing.s1h),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
