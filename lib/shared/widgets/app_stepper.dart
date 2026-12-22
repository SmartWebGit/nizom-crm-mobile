import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_slide_switcher.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// "−  2  +" (DESIGN.md, "AppStepper"): grey minus and soft-blue plus keys, 38 x 38 with a 2 px
/// edge, the value 18/800 between them. Each step ticks and sounds up or down; holding a key repeats
/// it, faster after a few steps; the number rolls up or down; the ends disable their key.
class AppStepper extends StatelessWidget {
  const AppStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
  });

  final int value;

  /// `null`: read-only.
  final ValueChanged<int>? onChanged;
  final int min;
  final int max;
  final int step;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final change = onChanged;

    Widget key({
      required IconData icon,
      required String label,
      required Color face,
      required Color edge,
      required Color foreground,
      required int next,
    }) {
      final enabled = change != null && next >= min && next <= max;
      return EdgePressable(
        onTap: enabled
            ? () {
                change(next);
                AppSounds.play(next > value ? AppSound.up : AppSound.down);
              }
            : null,
        face: enabled ? face : colors.secondaryFill,
        edge: enabled ? edge : colors.secondaryEdge,
        borderRadius: AppRadius.keyBorder,
        semanticLabel: label,
        repeatOnHold: true,
        child: SizedBox.square(
          dimension: AppSizes.stepper,
          child: Icon(
            icon,
            size: 20,
            color: enabled ? foreground : scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        key(
          icon: LucideIcons.minus,
          label: l10n.stepperDecrease,
          face: colors.secondaryFill,
          edge: colors.secondaryEdge,
          foreground: scheme.onSurface,
          next: value - step,
        ),
        SizedBox(
          width: AppSizes.stepper,
          // A bigger number rolls in from below, a smaller one from above.
          child: AppSlideSwitcher<int>(
            value: value,
            axis: Axis.vertical,
            shift: 0.6,
            clip: true,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        key(
          icon: LucideIcons.plus,
          label: l10n.stepperIncrease,
          face: colors.primarySoft,
          edge: colors.selectedBorder,
          foreground: colors.primaryText,
          next: value + step,
        ),
      ],
    );
  }
}
