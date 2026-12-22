import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segment_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented_thumb.dart';

/// One option of an [AppSegmented].
class AppSegment<T> {
  const AppSegment({
    required this.value,
    required this.label,
    this.icon,
    this.leading,
  });

  final T value;
  final String label;
  final IconData? icon;

  /// Any widget before the label (a flag, say); drawn after [icon] when both are given.
  final Widget? leading;
}

/// Segmented control for 2–4 options that switch a *mode* (language, theme, day / month, year): a
/// grey track (radius 11, inset 3) with a raised thumb under the selected option — white with a
/// 2 px edge in light, a lighter slate in dark (DESIGN.md, "AppSegmented"). Choosing ticks. Not the
/// same thing as folder tabs (parts of a screen) or filter chips (a pill that opens a choice).
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  static const double _padding = 3;
  static const double _height = AppSizes.segmented - _padding * 2;
  static const double _thumbRadius = AppRadius.sm;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final count = segments.length;
    final selectedIndex = segments.indexWhere((s) => s.value == selected);

    return Container(
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: colors.track,
        borderRadius: AppRadius.keyBorder,
      ),
      child: Stack(
        children: [
          if (selectedIndex >= 0)
            Positioned.fill(
              child: AppSegmentedThumb(
                index: selectedIndex,
                count: count,
                color: colors.thumb,
                edge: colors.thumbEdge,
                radius: _thumbRadius,
              ),
            ),
          Row(
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: AppSegmentButton(
                    segment: segments[i],
                    selected: i == selectedIndex,
                    onTap: () {
                      if (i == selectedIndex) return;
                      AppHaptics.tick();
                      onChanged(segments[i].value);
                      AppSounds.play(AppSound.tap);
                    },
                    radius: _thumbRadius,
                    height: _height,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
