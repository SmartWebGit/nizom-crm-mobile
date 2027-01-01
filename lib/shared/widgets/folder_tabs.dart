import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tab_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tab_panels.dart';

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
    required Widget this.child,
    this.expand = false,
  }) : builder = null;

  /// The tabs of a card: [builder] draws the panel of a tab, and a tab once opened stays as it was
  /// left (its data, what was unfolded) while the card is open. Going back and forth between the
  /// parts of one person asks the server for nothing twice.
  const FolderTabs.kept({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
    required Widget Function(T tab) this.builder,
  }) : child = null,
       expand = false;

  /// The panel takes all the height left and [child] scrolls inside it (a long list).
  final bool expand;

  final List<FolderTab<T>> tabs;
  final T selected;
  final ValueChanged<T> onChanged;

  /// The card under the tabs: the content of the selected tab.
  final Widget? child;

  /// The content of any tab ([FolderTabs.kept]).
  final Widget Function(T tab)? builder;

  static const double _activeHeight = 38;
  static const double _height = 32;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final border = BorderSide(color: colors.border, width: AppSizes.border);
    const top = Radius.circular(AppRadius.md);
    final panel = builder;

    final firstSelected = tabs.isNotEmpty && tabs.first.value == selected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < tabs.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.s1),
                FolderTabButton(
                  tab: tabs[i],
                  active: tabs[i].value == selected,
                  onTap: () {
                    if (tabs[i].value == selected) return;
                    AppHaptics.tick();
                    onChanged(tabs[i].value);
                    AppSounds.play(AppSound.tap);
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
                borderRadius: BorderRadius.only(
                  topLeft: firstSelected ? Radius.zero : top,
                  topRight: top,
                  bottomLeft: top,
                  bottomRight: top,
                ),
              ),
              child: panel != null
                  ? FolderTabPanels<T>(
                      tabs: [for (final tab in tabs) tab.value],
                      selected: selected,
                      builder: panel,
                    )
                  : _sizedPanel(
                      context,
                      AnimatedSwitcher(
                        duration: AppMotion.resolve(context, AppMotion.base),
                        reverseDuration: AppMotion.resolve(
                          context,
                          AppMotion.fast,
                        ),
                        switchInCurve: AppMotion.enter,
                        switchOutCurve: AppMotion.exitReverse,
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.topCenter,
                          children: [...previous, ?current],
                        ),
                        transitionBuilder: (child, animation) {
                          final isCurrent = child.key == ValueKey(selected);
                          return ExcludeSemantics(
                            excluding: !isCurrent,
                            child: IgnorePointer(
                              ignoring: !isCurrent,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey(selected),
                          child: child!,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sizedPanel(BuildContext context, Widget body) => expand
      ? body
      : AnimatedSize(
          duration: AppMotion.resolve(context, AppMotion.base),
          curve: AppMotion.standard,
          alignment: Alignment.topCenter,
          child: body,
        );

  Widget _panelSlot(Widget panel) => expand ? Expanded(child: panel) : panel;
}
