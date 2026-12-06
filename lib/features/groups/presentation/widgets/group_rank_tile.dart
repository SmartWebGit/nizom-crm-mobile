import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// The place in the rating on a small square: gold, silver and bronze for the first three, grey
/// after. The number says the place, so it does not rest on color.
class GroupRankTile extends StatelessWidget {
  const GroupRankTile(this.place, {super.key});

  /// 1 for the best.
  final int place;

  static const double _size = 26;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final (fill, text) = switch (place) {
      1 => (colors.warningFill, colors.onWarning),
      2 => (colors.disabledFill, scheme.onSurface),
      3 => (colors.warningEdge, colors.onWarning),
      _ => (colors.secondaryFill, scheme.onSurfaceVariant),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: AppRadius.smBorder),
      child: SizedBox.square(
        dimension: _size,
        child: Center(
          child: Text(
            '$place',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: text, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
