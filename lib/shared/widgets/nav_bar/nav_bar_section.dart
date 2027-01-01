import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/count_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/nav_bar/app_nav_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/nav_bar/nav_bar_arrow.dart';
import 'package:nizom_crm_mobile/shared/widgets/nav_bar/nav_bar_label.dart';

class NavBarSection extends StatelessWidget {
  const NavBarSection({
    super.key,
    required this.item,
    required this.selected,
    required this.activeness,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;

  /// 0 (inactive) … 1 (active), following the plate 1:1 without overshoot.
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
    final labelSpace = NavBarLabel.heightOf(context) + _gap;
    final side = _tile + (_activeTile - _tile) * t;
    final scale = side / _activeTile;
    final inset = _activeTile - side;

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
              NavBarArrow(
                icon: LucideIcons.chevronLeft,
                alignment: AlignmentDirectional.centerStart,
                opacity: (t - 0.5) * 2,
              ),
              NavBarArrow(
                icon: LucideIcons.chevronRight,
                alignment: AlignmentDirectional.centerEnd,
                opacity: (t - 0.5) * 2,
              ),
            ],
            if (t > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSpacing.s1h,
                child: NavBarLabel(text: item.label, activeness: t),
              ),
            // Fixed layout anchor + GPU translate/scale: zero per-frame relayout during swipes.
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.s1h,
              child: Transform.translate(
                offset: Offset(0, -(labelSpace * t + _lift * t)),
                child: Center(
                  heightFactor: 1,
                  child: SizedBox.square(
                    dimension: _activeTile,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Transform.scale(
                          scale: scale,
                          alignment: Alignment.bottomCenter,
                          child: _tileFace(context),
                        ),
                        if (!_looksActive && item.badge > 0)
                          Positioned(
                            top: -7,
                            right: -9,
                            child: Transform.translate(
                              offset: Offset(-inset / 2, inset),
                              child: CountBadge(count: item.badge),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tileFace(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final face = Color.lerp(colors.track, colors.primaryFill, activeness)!;
    final edge = Color.lerp(colors.thumbEdge, colors.primaryEdge, activeness)!;
    return DecoratedBox(
      decoration: BoxDecoration(color: edge, borderRadius: AppRadius.mdBorder),
      child: Padding(
        padding: const EdgeInsets.only(bottom: _innerEdge),
        child: SizedBox.expand(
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
        ),
      ),
    );
  }
}
