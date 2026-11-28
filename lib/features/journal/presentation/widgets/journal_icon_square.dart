import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// The 32 x 32 tinted square with an icon at the start of a journal row: the topic, the future
/// lesson, the status of a lesson (DESIGN.md, "Журнал").
class JournalIconSquare extends StatelessWidget {
  const JournalIconSquare({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  static const double size = 32;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.avatarBorder,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Icon(icon, size: 18, color: foreground),
      ),
    );
  }
}
