import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';

/// Rounded-square avatar of the tactile kit: the photo when there is one and it loads, otherwise
/// the initials on the person's soft color ([InitialsAvatar]). [radius] is half the side, as with
/// the old round avatar. Without [id] the color is picked from the name (stable as well).
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = AppSizes.avatar / 2,
    this.id,
  });

  final String name;
  final String? imageUrl;
  final double radius;
  final int? id;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final initials = InitialsAvatar(
      name: name,
      id: id ?? _stableHash(name),
      size: size,
    );
    final url = imageUrl;
    if (url == null) return initials;
    return ClipRRect(
      borderRadius: size >= AppSizes.avatarLarge
          ? AppRadius.lgBorder
          : AppRadius.avatarBorder,
      child: SizedBox.square(
        dimension: size,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          // A broken link keeps the initials visible instead of throwing.
          errorBuilder: (_, _, _) => initials,
          frameBuilder: (_, child, frame, wasSync) =>
              frame == null && !wasSync ? initials : child,
        ),
      ),
    );
  }

  /// `String.hashCode` may change between runs; this one does not.
  static int _stableHash(String text) {
    var hash = 0;
    for (final unit in text.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return hash;
  }
}
