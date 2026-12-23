import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Line — caption — line (DESIGN.md, "SectionDivider"): names a group of rows ("Уроки сегодня",
/// "Требует внимания") without a heavy heading.
class SectionDivider extends StatelessWidget {
  const SectionDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final line = Expanded(
      child: Container(height: AppSizes.border, color: scheme.outlineVariant),
    );
    return Semantics(
      header: true,
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            line,
            ConstrainedBox(
              // A long caption in a large font wraps, and the lines at its sides are still seen.
              constraints: BoxConstraints(
                maxWidth: math.max(0, box.maxWidth - 2 * AppSpacing.s4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            line,
          ],
        ),
      ),
    );
  }
}
