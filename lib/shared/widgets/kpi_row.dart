import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Horizontal strip of equally tall tiles (usually [MetricCard]s) that scrolls sideways when
/// they do not fit. Home screens show 2-3 of these under the greeting.
class KpiRow extends StatelessWidget {
  const KpiRow({super.key, required this.children, this.itemWidth = 168});

  final List<Widget> children;

  /// Width of one tile.
  final double itemWidth;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.s3),
              SizedBox(width: itemWidth, child: children[i]),
            ],
          ],
        ),
      ),
    );
  }
}
