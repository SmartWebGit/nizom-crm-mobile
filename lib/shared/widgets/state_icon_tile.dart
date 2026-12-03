import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// The 64 icon tile with an edge at the top of an empty or error state (DESIGN.md, "Состояния").
class StateIconTile extends StatelessWidget {
  const StateIconTile({super.key, required this.icon, this.error = false});

  final IconData icon;

  /// Soft red with a red icon instead of grey.
  final bool error;

  static const double size = 64;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    return EdgePressable(
      onTap: null,
      face: error ? colors.errorSoft : colors.secondaryFill,
      edge: error ? colors.problemBorder : colors.secondaryEdge,
      borderRadius: AppRadius.lgBorder,
      edgeHeight: AppSizes.edge,
      semanticsButton: false,
      child: SizedBox.square(
        dimension: size,
        child: Icon(
          icon,
          size: 30,
          color: error ? colors.errorText : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
