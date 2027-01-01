import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/count_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';

/// One tab of [FolderTabs]: taller and joined to the content when active.
class FolderTabButton<T> extends StatelessWidget {
  const FolderTabButton({
    super.key,
    required this.tab,
    required this.active,
    required this.onTap,
    required this.activeHeight,
    required this.height,
    required this.decoration,
    required this.style,
  });

  final FolderTab<T> tab;
  final bool active;
  final VoidCallback onTap;
  final double activeHeight;
  final double height;
  final BoxDecoration decoration;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.resolve(context, AppMotion.micro),
          curve: AppMotion.standard,
          height: active ? activeHeight : height,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: decoration,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tab.label, style: style, maxLines: 1),
              if (tab.count > 0) ...[
                const SizedBox(width: AppSpacing.s1h),
                CountBadge(count: tab.count, ring: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
