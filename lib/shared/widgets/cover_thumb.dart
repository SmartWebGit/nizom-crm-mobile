import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';

/// The picture of a course, a cluster or a group at the start of its row or header; without one, or
/// while it does not load, the tinted icon square of the kit ([AppIconSquare]). The phone's version
/// of the web's `CoverThumb`.
///
/// Decoration: the name stands next to it, so a screen reader skips the picture.
class CoverThumb extends StatelessWidget {
  const CoverThumb({
    super.key,
    required this.imageUrl,
    required this.icon,
    this.size = AppIconSquareSize.dense,
  });

  final String? imageUrl;

  /// What the thing is, when there is no picture of it.
  final IconData icon;
  final AppIconSquareSize size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final fallback = AppIconSquare(
      icon: icon,
      background: colors.primarySoft,
      foreground: colors.primaryText,
      size: size,
    );
    final url = imageUrl;
    if (url == null) return fallback;
    final pixels = size.dimension * MediaQuery.devicePixelRatioOf(context);
    return ClipRRect(
      borderRadius: size.borderRadius,
      child: SizedBox.square(
        dimension: size.dimension,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          // A photo straight from a camera would take tens of megabytes per row otherwise.
          cacheWidth: (pixels * _cropReserve).round(),
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => fallback,
          frameBuilder: (_, child, frame, wasSync) =>
              frame == null && !wasSync ? fallback : child,
        ),
      ),
    );
  }

  /// A wide picture is cropped to the square, so it is decoded larger than the square itself.
  static const _cropReserve = 2;
}
