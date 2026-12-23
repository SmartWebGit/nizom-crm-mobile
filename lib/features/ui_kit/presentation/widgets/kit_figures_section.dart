import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_chart.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_share_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_timeline.dart';

/// Figures over time: the columns chart (tap a column, or lead a finger along it), the share bar
/// and the steps of one thing.
class KitFiguresSection extends StatelessWidget {
  const KitFiguresSection({super.key});

  static const List<List<num>> _days = [
    [12, 0, 1],
    [30, 0, 0],
    [0, 0, 0],
    [22, 8, 0],
    [41, 0, 3],
    [35, 0, 0],
    [18, 0, 2],
  ];

  @override
  Widget build(BuildContext context) {
    return KitSection(
      title: 'Figures',
      children: [
        AppColumnsChart(
          totalTitle: 'Whole week',
          series: const [
            (label: 'Sent', tone: AppTone.success),
            (label: 'Blocked', tone: AppTone.warning),
            (label: 'Failed', tone: AppTone.error),
          ],
          entries: [
            for (final (index, values) in _days.indexed)
              (
                mark: 'Day ${index + 1}',
                title: 'Day ${index + 1} of the week',
                values: values,
              ),
          ],
        ),
        const AppShareBar(fraction: 0.72),
        const AppShareBar(fraction: 0.31, tone: AppTone.success),
        const AppTimeline(
          steps: [
            (title: 'Created', meta: '12.12.2026 10:00'),
            (title: 'Sent', meta: '12.12.2026 10:01'),
            (title: 'Delivered', meta: '12.12.2026 10:02'),
          ],
        ),
      ],
    );
  }
}
