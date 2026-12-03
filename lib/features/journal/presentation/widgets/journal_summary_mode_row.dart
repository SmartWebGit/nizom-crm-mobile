import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// The switch of the rows and "The rest" next to it; under it when the words of both do not fit in
/// one line, so that nothing is cut.
class JournalSummaryModeRow extends StatelessWidget {
  const JournalSummaryModeRow({
    super.key,
    required this.modes,
    required this.labels,
    required this.restLabel,
    required this.onRest,
  });

  final Widget modes;

  /// The words of the switch, to measure them.
  final List<String> labels;

  /// `null`: no button (everybody is marked, or the lesson cannot be changed).
  final String? restLabel;
  final VoidCallback onRest;

  @override
  Widget build(BuildContext context) {
    final label = restLabel;
    if (label == null) return modes;

    final style = Theme.of(context).textTheme.labelMedium;
    double widthOf(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    // Each half of the switch needs the longest word and its padding; the track has its own inset.
    final switchWidth =
        (labels.map(widthOf).reduce(math.max) + AppSpacing.s2 * 2) *
            labels.length +
        AppSpacing.s1h;
    final buttonWidth =
        widthOf(label) + AppButtonSize.small.horizontalPadding * 2;

    Widget button({required bool alone}) => AppButton(
      label: label,
      // Next to the switch there is no room for the icon.
      icon: alone ? LucideIcons.checkCheck : null,
      variant: AppButtonVariant.success,
      size: AppButtonSize.small,
      expanded: alone,
      onPressed: onRest,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (switchWidth + buttonWidth + AppSpacing.s1h <=
            constraints.maxWidth) {
          return Row(
            children: [
              Expanded(child: modes),
              const SizedBox(width: AppSpacing.s1h),
              button(alone: false),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            modes,
            const SizedBox(height: AppSpacing.s2),
            button(alone: true),
          ],
        );
      },
    );
  }
}
