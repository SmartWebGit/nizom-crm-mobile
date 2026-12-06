import 'dart:typed_data';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// The photo just picked, cropped the way the avatar will be.
class ProfilePickedPhoto extends StatelessWidget {
  const ProfilePickedPhoto({
    super.key,
    required this.bytes,
    required this.size,
  });

  final Uint8List bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.lgBorder,
      child: Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: size,
        height: size,
        errorBuilder: (_, _, _) => Icon(LucideIcons.user, size: size),
      ),
    );
  }
}
