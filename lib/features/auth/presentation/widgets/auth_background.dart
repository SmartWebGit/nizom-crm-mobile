import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Background artwork for the authentication screens.
///
/// The light theme uses the illustrated blue-and-white composition from the approved login
/// reference. The dark theme keeps the quieter, theme-tinted illustrations so the artwork does
/// not compete with dark surfaces or form controls.
///
/// Put this widget *above* the `Scaffold` and give the `Scaffold` a transparent background:
/// the screen body is resized when the keyboard opens, while the background stays in place.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});

  /// The screen. Its own background has to be transparent.
  final Widget child;

  static const String _lightBackgroundAsset =
      'assets/illustrations/auth_background.svg';
  static const String _ringsTopLeftAsset =
      'assets/illustrations/auth_corner_top_left.svg';
  static const String _capAsset =
      'assets/illustrations/auth_graduation_cap.svg';
  static const String _booksAsset = 'assets/illustrations/auth_books.svg';
  static const String _ringsBottomRightAsset =
      'assets/illustrations/auth_corner_bottom_right.svg';

  /// Sizes of the existing dark-theme pictures on the 390 x 844 design canvas.
  static const Size _ringsTopLeftSize = Size(200, 200);
  static const Size _capSize = Size(168, 130);
  static const Size _booksSize = Size(270, 170);
  static const Size _ringsBottomRightSize = Size(260, 260);

  static const double _designWidth = 390;
  static const double _designHeight = 844;
  static const double _minScale = 0.7;
  static const double _maxScale = 1.3;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final screen = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final scale = math
        .min(screen.width / _designWidth, screen.height / _designHeight)
        .clamp(_minScale, _maxScale)
        .toDouble();
    final tint = ColorFilter.mode(
      scheme.primary.withValues(alpha: 0.8),
      BlendMode.srcIn,
    );

    return ColoredBox(
      color: isDark ? scheme.surface : Colors.transparent,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!isDark)
            Positioned.fill(
              child: SvgPicture.asset(
                _lightBackgroundAsset,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                excludeFromSemantics: true,
              ),
            )
          else ...[
            Positioned(
              top: 0,
              left: 0,
              child: _Illustration(
                asset: _ringsTopLeftAsset,
                size: _ringsTopLeftSize * scale,
                colorFilter: tint,
              ),
            ),
            Positioned(
              top: topInset + 60 * scale,
              right: -28 * scale,
              child: _Illustration(
                asset: _capAsset,
                size: _capSize * scale,
                colorFilter: tint,
              ),
            ),
            Positioned(
              bottom: -6 * scale,
              left: -22 * scale,
              child: _Illustration(
                asset: _booksAsset,
                size: _booksSize * scale,
                colorFilter: tint,
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: _Illustration(
                asset: _ringsBottomRightAsset,
                size: _ringsBottomRightSize * scale,
                colorFilter: tint,
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

/// One decorative picture: invisible to screen readers.
class _Illustration extends StatelessWidget {
  const _Illustration({
    required this.asset,
    required this.size,
    required this.colorFilter,
  });

  final String asset;
  final Size size;
  final ColorFilter colorFilter;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: size.width,
      height: size.height,
      colorFilter: colorFilter,
      excludeFromSemantics: true,
    );
  }
}
