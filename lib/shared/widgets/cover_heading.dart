import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_thumb.dart';

/// The heading of a course's, a cluster's or a group's screen with its picture on the left; without
/// a picture the heading takes the whole width (an icon there would only repeat the screen).
class CoverHeading extends StatelessWidget {
  const CoverHeading({
    super.key,
    required this.imageUrl,
    required this.icon,
    required this.child,
  });

  final String? imageUrl;

  /// Shown while the picture loads and when it does not.
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null) return child;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CoverThumb(
          imageUrl: imageUrl,
          icon: icon,
          size: AppIconSquareSize.card,
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(child: child),
      ],
    );
  }
}
