import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_share_bar.dart';

/// One bar of a [ProportionBars] line: its share of the biggest value (0–1) and its colour.
typedef ProportionBar = ({double fraction, AppTone tone});

/// One line of a [ProportionBars]: a name, its figures as text and one bar per series.
class ProportionLine {
  const ProportionLine({
    required this.label,
    required this.value,
    required this.bars,
    this.note,
  });

  final String label;

  /// The figures, already written (`1 200 TJS`, `+ 1 200 / − 300`).
  final String value;
  final List<ProportionBar> bars;

  /// More figures in a quiet line under the bars (`Доставлено: 40 · Ошибки: 2`).
  final String? note;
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
                  LayoutBuilder(
                    builder: (context, constraints) => Row(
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
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth.isFinite
                                ? constraints.maxWidth * 0.5
                                : double.infinity,
                          ),
                          child: Text(
                            line.value,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final bar in line.bars) ...[
                    const SizedBox(height: AppSpacing.s1),
                    AppShareBar(fraction: bar.fraction, tone: bar.tone),
                  ],
                  if (line.note case final note? when note.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      note,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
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
