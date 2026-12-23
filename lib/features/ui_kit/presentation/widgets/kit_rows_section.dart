import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_icon_squares.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_popover.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_swipe_away.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/count_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';
import 'package:nizom_crm_mobile/shared/widgets/lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Canvas sheet "Бейджи, строки, вкладки": badges, icon squares, avatars, the four row states, the
/// section divider and folder tabs. A tap on the selected row opens a popover, a long press a menu.
class KitRowsSection extends StatefulWidget {
  const KitRowsSection({super.key});

  @override
  State<KitRowsSection> createState() => _KitRowsSectionState();
}

class _KitRowsSectionState extends State<KitRowsSection> {
  String _tab = 'all';

  @override
  Widget build(BuildContext context) {
    return KitSection(
      title: 'Badges, rows, tabs',
      children: [
        const Wrap(
          spacing: AppSpacing.s1h,
          runSpacing: AppSpacing.s1h,
          children: [
            StatusBadge(label: 'Active', tone: AppTone.success),
            StatusBadge(label: 'Approved', tone: AppTone.info),
            StatusBadge(label: 'Substitute', tone: AppTone.warning),
            StatusBadge(label: 'Critical', tone: AppTone.error),
            StatusBadge(label: 'Finished'),
            StatusBadge(label: 'Live', tone: AppTone.success, dot: true),
            CountBadge(count: 7, ring: false),
          ],
        ),
        const KitIconSquares(),
        Row(
          children: [
            for (var id = 0; id < 5; id++) ...[
              if (id > 0) const SizedBox(width: AppSpacing.s1h),
              InitialsAvatar(name: 'Kit Person', id: id),
            ],
          ],
        ),
        Builder(
          builder: (rowContext) => AppTile(
            title: 'Row · normal (long press: menu)',
            onTap: () {},
            onLongPress: () => showAppMenu<String>(
              rowContext,
              items: const [
                AppMenuItem(value: 'open', label: 'Open profile'),
                AppMenuItem(value: 'comment', label: 'Add a comment'),
                AppMenuItem(
                  value: 'cancel',
                  label: 'Cancel lesson',
                  danger: true,
                ),
              ],
            ),
          ),
        ),
        Builder(
          builder: (rowContext) => AppTile(
            title: 'Row · selected (tap: popover)',
            state: TileState.selected,
            leading: const InitialsAvatar(name: 'Nigina Alieva', id: 1),
            onTap: () => showAppPopover<void>(
              rowContext,
              builder: (_) => const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppPopoverRow(
                    label: 'Attendance',
                    value: '96%',
                    divider: false,
                  ),
                  AppPopoverRow(label: 'Last grade', value: '9'),
                ],
              ),
            ),
          ),
        ),
        const AppTile(
          title: 'Row · needs attention',
          state: TileState.attention,
        ),
        const AppTile(title: 'Row · problem', state: TileState.problem),
        AppSwipeAway(
          id: 'kit',
          icon: LucideIcons.archive,
          label: 'Remove',
          // The sample stays: a real list drops the row.
          onRemove: () async => false,
          child: const AppTile(title: 'Row · push it to the left'),
        ),
        LessonRow(
          time: '14:00',
          title: 'Lesson row · now',
          subtitle: 'until 15:30 · Room 204',
          live: true,
          badge: const StatusBadge(
            label: 'Now',
            tone: AppTone.info,
            solid: true,
          ),
          onTap: () {},
        ),
        LessonRow(
          time: '16:00',
          title: 'Lesson row · later',
          subtitle: 'until 17:30 · Room 101',
          badge: const StatusBadge(label: 'in 1 h'),
          onTap: () {},
        ),
        const SectionDivider(label: 'Section divider'),
        FolderTabs<String>(
          tabs: const [
            FolderTab(value: 'all', label: 'Active tab'),
            FolderTab(value: 'other', label: 'Other', count: 2),
          ],
          selected: _tab,
          onChanged: (value) => setState(() => _tab = value),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s3),
            child: Text(
              _tab == 'all'
                  ? 'Content of the active tab'
                  : 'Content of the other tab',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ],
    );
  }
}
