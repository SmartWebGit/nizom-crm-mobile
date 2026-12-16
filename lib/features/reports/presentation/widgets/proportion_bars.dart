import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// One bar of a [ProportionBars] line: its share of the biggest value (0–1) and its colour.
typedef ProportionBar = ({double fraction, AppTone tone});

/// One line of a [ProportionBars]: a name, its figures as text and one bar per series.
class ProportionLine {
  const ProportionLine({
    required this.label,
    required this.value,
    required this.bars,
  });

  final String label;

  /// The figures, already written (`1 200 TJS`, `+ 1 200 / − 300`).
  final String value;
  final List<ProportionBar> bars;
}

/// A chart without a chart package (`nizom-docs/mobile`: numbers first): lines of a name and its
/// figure, each with a thin bar as long as its share of the biggest value. The figure is always
/// written, so the bar only helps the eye compare.
class ProportionBars extends StatelessWidget {
  const ProportionBars({super.key, required this.lines});

  final List<ProportionLine> lines;

  /// [value] as a share of [max], 0 when there is nothing to compare with.
  static double share(num value, num max) =>
      max <= 0 ? 0 : (value.abs() / max).clamp(0, 1).toDouble();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    Color fill(AppTone tone) => switch (tone) {
      AppTone.success => colors.successFill,
      AppTone.error => colors.errorFill,
      AppTone.warning => colors.warningFill,
      AppTone.info => colors.primaryFill,
      AppTone.neutral => colors.neutral,
    };

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          line.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Text(
                        line.value,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  for (final bar in line.bars) ...[
                    const SizedBox(height: AppSpacing.s1),
                    ClipRRect(
                      borderRadius: AppRadius.smBorder,
                      child: ColoredBox(
                        color: colors.track,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FractionallySizedBox(
                            widthFactor: bar.fraction,
                            child: SizedBox(
                              height: AppSpacing.s1h,
                              child: ColoredBox(color: fill(bar.tone)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
