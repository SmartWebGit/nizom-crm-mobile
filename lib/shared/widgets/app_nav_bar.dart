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
/// One plate glides between sections. With [position] it stands exactly where the screens are, so it
/// moves with the finger that drags them (`SectionPosition`); without it a new [selectedIndex] makes
/// it slide there by itself. A horizontal swipe on the bar also moves to the next or previous
/// section. Every change ticks. A tap on the active section calls [onReselected] (back to the start
/// of the section).
class AppNavBar extends StatefulWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.onReselected,
    this.position,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback? onReselected;

  /// Where the screens stand, in sections (1.5 = halfway between the second and the third).
  final Animation<double>? position;

  /// Height of the bar without the device's bottom inset, at the normal text size.
  static const double height = 68;

  /// The label grows with the system text size up to this; beyond it the sections would not fit.
  static const double maxLabelScale = 1.3;

  /// [height] plus what a larger system text adds to the label.
  static double heightOf(BuildContext context) =>
      height + _NavLabel.heightOf(context) - _NavLabel.baseHeight;

  /// How much wider the active section is than the others.
  static const double activeGrow = 0.7;

  /// A swipe on the bar faster than this (dp/s) switches the section.
  static const double swipeVelocity = 250;

  @override
  State<AppNavBar> createState() => _AppNavBarState();
}

class _AppNavBarState extends State<AppNavBar>
    with SingleTickerProviderStateMixin {
  /// Where the plate stands when nobody gives [AppNavBar.position].
  late final AnimationController _own = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );

  @override
  void didUpdateWidget(AppNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      // From wherever the plate is now.
      _own.animateTo(
        widget.selectedIndex.toDouble(),
        duration: AppMotion.resolve(context, AppMotion.tab),
        curve: AppMotion.curve,
      );
    }
  }

  @override
  void dispose() {
    _own.dispose();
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

  Animation<double> get _position => widget.position ?? _own;

  double get _visiblePosition {
    final last = (widget.items.length - 1).toDouble();
    return _position.value.clamp(0.0, last < 0 ? 0.0 : last);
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
              height: AppNavBar.heightOf(context),
              child: AnimatedBuilder(
                animation: _position,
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

  /// Between the tile and the label.
  static const double _gap = 2;

  /// The section looks active (icon, no badge) once the plate is more than halfway over it.
  bool get _looksActive => activeness >= 0.5;

  @override
  Widget build(BuildContext context) {
    final t = activeness;
    // Size and lift pass their target a touch and settle, like a key that springs up. The tile is
    // placed from the bottom and may stick out of the bar: nothing here depends on the sum of the
    // heights, so the overshoot or a large text cannot overflow.
    final pop = AppMotion.popCurve.transform(t);
    final labelSpace = _NavLabel.heightOf(context) + _gap;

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
            if (t > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSpacing.s1h,
                child: _NavLabel(text: item.label, activeness: t),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.s1h + labelSpace * t + _lift * pop,
              child: Center(
                heightFactor: 1,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _tileFace(context, pop),
                    if (!_looksActive && item.badge > 0)
                      Positioned(
                        top: -7,
                        right: -9,
                        child: CountBadge(count: item.badge),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tileFace(BuildContext context, double pop) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final side = _tile + (_activeTile - _tile) * pop;
    final face = Color.lerp(colors.track, colors.primaryFill, activeness)!;
    final edge = Color.lerp(colors.thumbEdge, colors.primaryEdge, activeness)!;
    return Container(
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
          _looksActive ? item.selectedIcon : item.icon,
          size: 20,
          color: Color.lerp(
            scheme.onSurfaceVariant,
            colors.onSuccess,
            activeness,
          ),
        ),
      ),
    );
  }
}

/// Name of the active section: rises into place while it fades in. Its line is always
/// [heightOf] tall, also with the Tajik letters that come from the fallback font.
class _NavLabel extends StatelessWidget {
  const _NavLabel({required this.text, required this.activeness});

  final String text;
  final double activeness;

  /// Line height at the normal text size.
  static const double baseHeight = 16;

  /// How far (dp) it rises.
  static const double _rise = 4;

  static TextScaler _scaler(BuildContext context) =>
      MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: AppNavBar.maxLabelScale);

  static double heightOf(BuildContext context) =>
      _scaler(context).scale(baseHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.w700,
    );
    return Transform.translate(
      offset: Offset(0, _rise * (1 - activeness)),
      child: Opacity(
        opacity: activeness,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          textScaler: _scaler(context),
          strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
          style: style,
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
