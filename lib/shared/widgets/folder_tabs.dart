import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/count_badge.dart';

/// One tab of [FolderTabs].
class FolderTab<T> {
  const FolderTab({required this.value, required this.label, this.count = 0});

  final T value;
  final String label;

  /// A red counter inside the tab ("Непрочитанные 2"); 0 draws none.
  final int count;
}

/// Folder tabs (DESIGN.md, "FolderTabs"): the active tab is white and grows into the card [child]
/// under it (its border has no bottom side), the others sit lower on the grey track color with a
/// muted label. They switch *parts of a screen* ("Активные / Завершённые / Кластеры"); a mode of
/// the same content is [AppSegmented].
class FolderTabs<T> extends StatelessWidget {
  const FolderTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
    required this.child,
    this.expand = false,
  });

  /// The panel takes all the height left and [child] scrolls inside it (a long list).
  final bool expand;

  final List<FolderTab<T>> tabs;
  final T selected;
  final ValueChanged<T> onChanged;

  /// The card under the tabs: the content of the selected tab.
  final Widget child;

  static const double _activeHeight = 38;
  static const double _height = 32;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final border = BorderSide(color: colors.border, width: AppSizes.border);
    const top = Radius.circular(AppRadius.md);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < tabs.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.s1),
                _Tab(
                  tab: tabs[i],
                  active: tabs[i].value == selected,
                  onTap: () {
                    if (tabs[i].value == selected) return;
                    AppHaptics.tick();
                    onChanged(tabs[i].value);
                  },
                  activeHeight: _activeHeight,
                  height: _height,
                  decoration: tabs[i].value == selected
                      ? BoxDecoration(
                          color: colors.card,
                          borderRadius: const BorderRadius.vertical(top: top),
                          border: Border(
                            top: border,
                            left: border,
                            right: border,
                          ),
                        )
                      : BoxDecoration(
                          color: colors.track,
                          borderRadius: const BorderRadius.vertical(top: top),
                        ),
                  style: textTheme.labelMedium?.copyWith(
                    color: tabs[i].value == selected
                        ? scheme.onSurface
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        // The active tab overlaps the card's top border by its width, so they read as one sheet.
        _panelSlot(
          Transform.translate(
            offset: const Offset(0, -AppSizes.border),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card,
                border: Border.fromBorderSide(border),
                borderRadius: const BorderRadius.only(
                  topRight: top,
                  bottomLeft: top,
                  bottomRight: top,
                ),
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.resolve(context, AppMotion.base),
                switchInCurve: AppMotion.curve,
                switchOutCurve: AppMotion.curve,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previous, ?current],
                ),
                child: KeyedSubtree(key: ValueKey(selected), child: child),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _panelSlot(Widget panel) => expand ? Expanded(child: panel) : panel;
}

class _Tab<T> extends StatelessWidget {
  const _Tab({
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
          duration: AppMotion.resolve(context, AppMotion.fast),
          curve: AppMotion.curve,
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
