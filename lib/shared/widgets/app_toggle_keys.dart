import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// A row of short keys of one width (the days of the week), any number of them on. Each key has an
/// edge like the journal keys; a key that is on is blue with white text, so the row never changes
/// its shape. A tap turns a key on or off with a tick and the sound of its new
/// state.
///
/// The widget holds no state: the caller keeps [value] and updates it in [onChanged].
class AppToggleKeys<T> extends StatelessWidget {
  const AppToggleKeys({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final List<AppSelectOption<T>> options;
  final Set<T> value;
  final ValueChanged<Set<T>> onChanged;
  final bool enabled;

  void _toggle(T option) {
    final on = !value.contains(option);
    onChanged(on ? {...value, option} : ({...value}..remove(option)));
    AppSounds.play(on ? AppSound.on : AppSound.off);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.labelLarge;
    return Row(
      children: [
        for (final (index, option) in options.indexed) ...[
          if (index > 0) const SizedBox(width: AppSpacing.s1h),
          Expanded(
            child: EdgePressable(
              onTap: enabled ? () => _toggle(option.value) : null,
              face: value.contains(option.value)
                  ? colors.primaryFill
                  : colors.secondaryFill,
              edge: value.contains(option.value)
                  ? colors.primaryEdge
                  : colors.secondaryEdge,
              borderRadius: AppRadius.keyBorder,
              selected: value.contains(option.value),
              semanticLabel: option.label,
              child: SizedBox(
                height: AppSizes.statusKey,
                child: Center(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: textStyle?.copyWith(
                      color: value.contains(option.value)
                          ? colors.onSuccess
                          : enabled
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
