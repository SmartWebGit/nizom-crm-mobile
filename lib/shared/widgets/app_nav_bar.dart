import 'package:flutter/foundation.dart';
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
/// arrows beside it say the sections can be swiped.
///
/// One plate glides between sections: on a tap it slides to the new one, and while a finger
/// swipes the screen ([dragProgress] from `SectionSwipe`) it follows the finger. A horizontal swipe
/// on the bar itself also moves to the next or previous section. Every change ticks. A tap on the
/// active section calls [onReselected] (back to the start of the section).
class AppNavBar extends StatefulWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.onReselected,
    this.dragProgress,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback? onReselected;

  /// How far a swipe on the screen has pulled the next (+) or previous (−) section, in sections.
  final ValueListenable<double>? dragProgress;

  /// Height of the bar without the device's bottom inset.
  static const double height = 68;

  /// How much wider the active section is than the others.
  static const double activeGrow = 0.7;

  /// A swipe on the bar faster than this (dp/s) switches the section.
  static const double swipeVelocity = 250;

  @override
  State<AppNavBar> createState() => _AppNavBarState();
}

class _AppNavBarState extends State<AppNavBar>
    with SingleTickerProviderStateMixin {
  /// Where the plate stands, in sections (1.5 = halfway between the second and the third).
  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );

  @override
  void didUpdateWidget(AppNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      // From wherever the plate is now, so a finished swipe goes on without a jump.
      _position.animateTo(
        widget.selectedIndex.toDouble(),
        duration: AppMotion.resolve(context, AppMotion.tab),
        curve: AppMotion.curve,
      );
    }
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index == widget.selectedIndex ||
        index < 0 ||
        index >= widget.items.length) {
      return;
    }
    AppHaptics.tick();
    widget.onSelected(index);
  }

  void _tap(int index) {
    if (index != widget.selectedIndex) return _select(index);
    final onReselected = widget.onReselected;
    if (onReselected == null) return;
    AppHaptics.tick();
    onReselected();
  }

  void _swipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < AppNavBar.swipeVelocity) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final forward = (velocity < 0) != rtl;
    _select(widget.selectedIndex + (forward ? 1 : -1));
  }

  double get _visiblePosition {
    final last = (widget.items.length - 1).toDouble();
    final drag = widget.dragProgress?.value ?? 0;
    return (_position.value + drag).clamp(0.0, last < 0 ? 0.0 : last);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final drag = widget.dragProgress;

    return Semantics(
      container: true,
      hint: context.l10n.navSwipeHint,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: _swipe,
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
              height: AppNavBar.height,
              child: AnimatedBuilder(
                animation: Listenable.merge([_position, ?drag]),
                builder: (context, _) => LayoutBuilder(
                  builder: (context, constraints) =>
                      _sections(constraints.maxWidth, _visiblePosition),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The sections laid out for the plate at [position]: the closer a section is to it, the wider.
  Widget _sections(double width, double position) {
    final items = widget.items;
    final weights = [
      for (var i = 0; i < items.length; i++)
        1 + AppNavBar.activeGrow * _closeness(i, position),
    ];
    final total = weights.fold<double>(0, (sum, weight) => sum + weight);
    final widths = [for (final weight in weights) width * weight / total];
    final starts = <double>[];
    var start = 0.0;
    for (final sectionWidth in widths) {
      starts.add(start);
      start += sectionWidth;
    }

    // The plate spans the section under it, or part of two while it travels between them.
    final lower = position.floor().clamp(0, items.length - 1);
    final upper = (lower + 1).clamp(0, items.length - 1);
    final travel = position - lower;
    final plateStart = starts[lower] + (starts[upper] - starts[lower]) * travel;
    final plateWidth = widths[lower] + (widths[upper] - widths[lower]) * travel;

    return Stack(
      children: [
        PositionedDirectional(
          start: plateStart,
          width: plateWidth,
          top: 0,
          bottom: 0,
          child: const _Plate(),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++)
              SizedBox(
                width: widths[i],
                child: _NavSection(
                  item: items[i],
                  selected: i == widget.selectedIndex,
                  activeness: _closeness(i, position),
                  onTap: () => _tap(i),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// 1 for the section under [position], falling to 0 one section away.
  static double _closeness(int index, double position) =>
      (1 - (index - position).abs()).clamp(0.0, 1.0);
}

/// The soft plate under the active section.
class _Plate extends StatelessWidget {
  const _Plate();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appColors.primarySoft,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.lg),
        ),
      ),
    );
  }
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

  /// 0 (inactive) … 1 (active), following the plate.
  final double activeness;
  final VoidCallback onTap;

  static const double _tile = 36;
  static const double _activeTile = 44;
  static const double _lift = 6;
  static const double _innerEdge = 4;

  /// How far (dp) the label rises into place as the section becomes active.
  static const double _labelRise = 4;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final t = activeness;
    // Size and lift pass their target a touch and settle, like a key that springs up.
    final pop = AppMotion.popCurve.transform(t);
    final side = _tile + (_activeTile - _tile) * pop;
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
                      offset: Offset(0, -_lift * pop),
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
                      Transform.translate(
                        offset: Offset(0, _labelRise * (1 - t)),
                        child: Opacity(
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
