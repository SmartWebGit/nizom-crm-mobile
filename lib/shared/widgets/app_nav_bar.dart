import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/nav_bar/app_nav_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/nav_bar/nav_bar_label.dart';
import 'package:nizom_crm_mobile/shared/widgets/nav_bar/nav_bar_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/nav_bar/nav_bar_section.dart';

export 'package:nizom_crm_mobile/shared/widgets/nav_bar/app_nav_item.dart';

/// Bottom navigation of the tactile kit (DESIGN.md, "Нижнее меню"): a solid strip with a top
/// border. Inactive sections are small grey tiles with an inner edge; the active one is wider
/// (×1.7), sits on a soft-blue plate, its tile is blue, raised by 6 and carries the label. The
/// arrows beside it say the sections can be swiped.
///
/// One plate glides between sections. With [position] it stands exactly where the screens are, so it
/// moves with the finger that drags them (`SectionPosition`); without it a new [selectedIndex] makes
/// it glide there with [AppMotion.sectionSpring]. A horizontal swipe on the bar also moves to the
/// next or previous section. Every change ticks. A tap on the active section calls [onReselected]
/// (back to the start of the section).
class AppNavBar extends StatefulWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.onReselected,
    this.position,
    this.playSound = true,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback? onReselected;

  /// Where the screens stand, in sections (1.5 = halfway between the second and the third).
  final Animation<double>? position;

  /// Plays the tap sound immediately on selection; set `false` when the host confirms navigation
  /// asynchronously (e.g. `LeaveGuard` in `AppShell`) and plays the sound itself.
  final bool playSound;

  /// Height of the bar without the device's bottom inset, at the normal text size.
  static const double height = 68;

  /// Room reserved above the bar's top border for the lifted active tile and its spring overshoot,
  /// so the tile never overlaps content near the bottom of a screen (or in landscape).
  static const double topClearance = AppSpacing.s2;

  /// The label grows with the system text size up to this; beyond it the sections would not fit.
  static const double maxLabelScale = 1.3;

  /// [height] plus what a larger system text adds to the label.
  static double heightOf(BuildContext context) =>
      height + NavBarLabel.heightOf(context) - NavBarLabel.baseHeight;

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
    if (widget.position == null &&
        oldWidget.selectedIndex != widget.selectedIndex) {
      final target = widget.selectedIndex.toDouble();
      if (AppMotion.reduced(context)) {
        _own
          ..stop()
          ..value = target;
      } else {
        _own.animateWith(
          AppMotion.spring(
            AppMotion.sectionSpring,
            from: _own.value,
            to: target,
            velocity: _own.isAnimating ? _own.velocity : 0,
          ),
        );
      }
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
    if (widget.playSound) AppSounds.play(AppSound.tap);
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
    final mediaPadding = MediaQuery.paddingOf(context);
    final leftPad = math.max(mediaPadding.left, AppSpacing.s1);
    final rightPad = math.max(mediaPadding.right, AppSpacing.s1);
    final bottomPad = math.max(mediaPadding.bottom, AppSpacing.s3);

    return RepaintBoundary(
      child: Semantics(
        container: true,
        hint: context.l10n.navSwipeHint,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: _swipe,
          child: Padding(
            padding: const EdgeInsets.only(top: AppNavBar.topClearance),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card,
                border: Border(
                  top: BorderSide(color: colors.border, width: AppSizes.border),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(leftPad, 0, rightPad, bottomPad),
                child: SizedBox(
                  height: AppNavBar.heightOf(context),
                  child: LayoutBuilder(
                    builder: (context, constraints) => AnimatedBuilder(
                      animation: _position,
                      builder: (context, _) =>
                          _sections(constraints.maxWidth, _visiblePosition),
                    ),
                  ),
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
          child: const NavBarPlate(),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++)
              SizedBox(
                width: widths[i],
                child: NavBarSection(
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
