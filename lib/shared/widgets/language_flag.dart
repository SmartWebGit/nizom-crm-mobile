import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// A small flag from `assets/flags/` (SVG), cropped to one size whatever the flag's own
/// proportions (Tajikistan is 2:1, the UK 5:3). A hairline border keeps white stripes (Russia)
/// from melting into a white background. Decorative: the language's code is written next to it.
class LanguageFlag extends StatelessWidget {
  const LanguageFlag({super.key, required this.asset});

  final String asset;

  static const double width = 24;
  static const double height = 16;
  static const double _radius = 2;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_radius);
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: SvgPicture.asset(
            asset,
            width: width,
            height: height,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
