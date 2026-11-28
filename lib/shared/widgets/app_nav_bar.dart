import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/count_badge.dart';

/// One section of [AppNavBar].
class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;

  /// Red counter on the tile of an inactive section (unmarked lessons).
  final int badge;
}

/// Bottom navigation of the tactile kit (DESIGN.md, "Нижнее меню"): a solid strip with a top
/// border. Inactive sections are small grey tiles with an inner edge; the active one is wider
/// (×1.7), sits on a soft-blue plate, its tile is blue, raised by 6 and carries the label. The
/// arrows beside it say the sections can be swiped: a horizontal swipe on the bar moves to the
/// next or previous one. Every change ticks. A tap on the active section calls [onReselected]
/// (back to the start of the section).
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.onReselected,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback? onReselected;

  /// Height of the bar without the device's bottom inset.
  static const double height = 68;

  /// How much wider the active section is than the others.
  static const double _activeGrow = 0.7;

  /// A swipe faster than this (dp/s) switches the section.
  static const double _swipeVelocity = 250;

  void _select(int index) {
    if (index == selectedIndex || index < 0 || index >= items.length) return;
    AppHaptics.tick();
    onSelected(index);
  }

  void _tap(int index) {
    if (index != selectedIndex) return _select(index);
    if (onReselected == null) return;
    AppHaptics.tick();
    onReselected!();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Semantics(
      container: true,
      hint: context.l10n.navSwipeHint,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity.abs() < _swipeVelocity) return;
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final forward = (velocity < 0) != rtl;
          _select(selectedIndex + (forward ? 1 : -1));
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.card,
            border: Border(
              top: BorderSide(color: colors.border, width: AppSizes.border),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s1,
              0,
              AppSpacing.s1,
              bottomInset > 0 ? bottomInset : AppSpacing.s3,
            ),
            child: SizedBox(
              height: height,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: selectedIndex.toDouble()),
                duration: AppMotion.resolve(context, AppMotion.base),
                curve: AppMotion.curve,
                builder: (context, position, _) => Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        // Integer flex values from a smooth weight, so the plate glides.
                        flex:
                            (100 * (1 + _activeGrow * _closeness(i, position)))
                                .round(),
                        child: _NavSection(
                          item: items[i],
                          selected: i == selectedIndex,
                          activeness: _closeness(i, position),
                          onTap: () => _tap(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 1 for the section under [position], falling to 0 one section away.
  static double _closeness(int index, double position) =>
      (1 - (index - position).abs()).clamp(0.0, 1.0);
}

class _NavSection extends StatelessWidget {
  const _NavSection({
    required this.item,
    required this.selected,
    required this.activeness,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;

  /// 0 (inactive) … 1 (active), animated between sections.
  final double activeness;
  final VoidCallback onTap;

  static const double _tile = 36;
  static const double _activeTile = 44;
  static const double _lift = 6;
  static const double _innerEdge = 4;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final t = activeness;
    final side = _tile + (_activeTile - _tile) * t;
    final face = Color.lerp(colors.track, colors.primaryFill, t)!;
    final edge = Color.lerp(colors.thumbEdge, colors.primaryEdge, t)!;
    final iconColor = Color.lerp(scheme.onSurfaceVariant, colors.onSuccess, t)!;

    final tile = Container(
      width: side,
      height: side,
      decoration: BoxDecoration(color: edge, borderRadius: AppRadius.mdBorder),
      padding: const EdgeInsets.only(bottom: _innerEdge),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: face,
          borderRadius: AppRadius.mdBorder,
        ),
        child: Icon(
          selected ? item.selectedIcon : item.icon,
          size: 20,
          color: iconColor,
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The soft plate under the active section.
            Positioned.fill(
              child: Opacity(
                opacity: t,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(AppRadius.lg),
                    ),
                  ),
                ),
              ),
            ),
            if (t > 0.5) ...[
              _Arrow(
                icon: Icons.chevron_left_rounded,
                alignment: AlignmentDirectional.centerStart,
                opacity: (t - 0.5) * 2,
              ),
              _Arrow(
                icon: Icons.chevron_right_rounded,
                alignment: AlignmentDirectional.centerEnd,
                opacity: (t - 0.5) * 2,
              ),
            ],
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.translate(
                      offset: Offset(0, -_lift * t),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          tile,
                          if (!selected && item.badge > 0)
                            Positioned(
                              top: -7,
                              right: -9,
                              child: CountBadge(count: item.badge),
                            ),
                        ],
                      ),
                    ),
                    if (t > 0) ...[
                      SizedBox(height: 2 * t),
                      Opacity(
                        opacity: t,
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.icon,
    required this.alignment,
    required this.opacity,
  });

  final IconData icon;
  final AlignmentGeometry alignment;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Align(
          alignment: alignment,
          child: Opacity(
            opacity: opacity,
            child: Icon(
              icon,
              size: 16,
              color: context.appColors.selectedBorder,
            ),
          ),
        ),
      ),
    );
  }
}
