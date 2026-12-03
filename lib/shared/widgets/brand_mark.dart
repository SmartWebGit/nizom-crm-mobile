import 'package:material_ui/material_ui.dart';

/// The Nizom "n with a graduation cap" mark on a white tile.
///
/// The tile is white in both themes on purpose: the mark has a navy cap that would sink into a
/// dark surface, so the mark never sits straight on the screen background.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72});

  /// Side of the tile; the mark inside takes ~72% of it.
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: scheme.outlineVariant),
      ),
      // Decorative: the app name is always written next to it.
      child: Image.asset(
        'assets/brand/nizom_mark.png',
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
  }
}
