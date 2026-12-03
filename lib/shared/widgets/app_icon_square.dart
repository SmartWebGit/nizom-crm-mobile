import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// The size of an [AppIconSquare]: the square, the icon in it and its corners.
enum AppIconSquareSize {
  /// 26: the icon of a counter plate on "Today".
  small(AppSizes.iconSquareSmall, 16, AppRadius.smBorder),

  /// 32: a journal row (the topic, a future lesson, the status of a lesson).
  dense(AppSizes.iconSquareDense, 18, AppRadius.avatarBorder),

  /// 34: an ordinary row (profile, "Needs attention", a payslip line) and a stat plate.
  medium(AppSizes.iconSquare, 18, AppRadius.avatarBorder),

  /// 40: a notification.
  large(AppSizes.iconSquareLarge, 20, AppRadius.avatarBorder),

  /// 52: a card that leads with its icon (a cluster).
  card(AppSizes.iconSquareCard, 26, AppRadius.avatarBorder);

  const AppIconSquareSize(this.dimension, this.iconSize, this.borderRadius);

  final double dimension;
  final double iconSize;
  final BorderRadius borderRadius;
}

/// A tinted square with an icon at the start of a row or on a plate: what the row is about, at a
/// glance (DESIGN.md: profile rows, "Требует внимания", notifications, the journal, payslip lines).
///
/// With [edge] the square stands on a 2 px edge, like the kit's keys; without it, it is flat. It
/// never reacts to taps itself: the row or plate around it does. The icon is decoration, so a
/// screen reader reads the row's text, not the square.
class AppIconSquare extends StatelessWidget {
  const AppIconSquare({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    this.edge,
    this.size = AppIconSquareSize.medium,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  /// The strip under the square. `null`: a flat square.
  final Color? edge;

  final AppIconSquareSize size;

  @override
  Widget build(BuildContext context) {
    final square = SizedBox.square(
      dimension: size.dimension,
      child: Icon(icon, size: size.iconSize, color: foreground),
    );
    final edgeColor = edge;
    if (edgeColor == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: size.borderRadius,
        ),
        child: square,
      );
    }
    return EdgePressable(
      onTap: null,
      face: background,
      edge: edgeColor,
      borderRadius: size.borderRadius,
      semanticsButton: false,
      child: square,
    );
  }
}
