import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The background of the login screen: flat and light, in the school theme. Rings in two corners,
/// a graduation cap at the top right and a stack of books at the bottom left, all in one quiet
/// shade of the brand blue. No gradients, blur, glass or shadows (DESIGN.md).
///
/// The art is four SVG files in `assets/illustrations/`, drawn in black with transparency. Here
/// they are tinted with the theme's `primary`, so the light and the dark theme use the same
/// files. The pictures are laid out for a 390 x 844 phone and scale with the screen.
///
/// Put this widget *above* the `Scaffold` and give the `Scaffold` a transparent background: the
/// screen body is resized when the keyboard opens, the art is not, so it stays where it is.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});

  /// The screen. Its own background has to be transparent.
  final Widget child;

  static const String _ringsTopLeftAsset =
      'assets/illustrations/auth_corner_top_left.svg';
  static const String _capAsset =
      'assets/illustrations/auth_graduation_cap.svg';
  static const String _booksAsset = 'assets/illustrations/auth_books.svg';
  static const String _ringsBottomRightAsset =
      'assets/illustrations/auth_corner_bottom_right.svg';

  /// Sizes of the pictures on the 390 x 844 phone they were drawn for.
  static const Size _ringsTopLeftSize = Size(200, 200);
  static const Size _capSize = Size(168, 130);
  static const Size _booksSize = Size(270, 170);
  static const Size _ringsBottomRightSize = Size(260, 260);

  static const double _designWidth = 390;
  static const double _designHeight = 844;

  /// The art never shrinks below this on a small phone or grows beyond that on a tablet.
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
    // `srcIn` keeps the transparency of the SVG and swaps its black for the tint.
    final tint = ColorFilter.mode(
      scheme.primary.withValues(alpha: isDark ? 0.8 : 1.0),
      BlendMode.srcIn,
    );

    return ColoredBox(
      // White with a breath of blue; the shapes carry the rest of the blue.
      color: Color.alphaBlend(
        scheme.primary.withValues(alpha: 0.04),
        scheme.surface,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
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
            // Level with the logo, to the right of it, partly beyond the edge of the screen.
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
