import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// One key of the calendar (a day, a month, a year), drawn like a journal status key:
/// - an ordinary key: grey with an edge; [alert] paints the text red (Sundays);
/// - [current] (today, this month, this year): soft blue with a blue border;
/// - [selected]: blue key, white text;
/// - [inRange] (a day between the ends of a range): soft blue key, blue text, no border;
/// - disabled (outside the allowed range): no key, a faded text that cannot be tapped.
///
/// A [caption] (the initials of who teaches on that day) goes under the text in small letters.
///
/// A tap ticks and plays the "select" sound.
class AppCalendarKey extends StatelessWidget {
  const AppCalendarKey({
    super.key,
    required this.text,
    required this.semanticLabel,
    required this.enabled,
    required this.selected,
    required this.current,
    required this.onTap,
    this.alert = false,
    this.inRange = false,
    this.caption,
  });

  final String text;

  /// A few letters under [text]; say in [semanticLabel] what they mean.
  final String? caption;

  /// What a screen reader says (the full date, "March 2026").
  final String semanticLabel;
  final bool enabled;
  final bool selected;
  final bool current;
  final bool alert;

  /// Between the two ends of a picked range (the ends themselves are [selected]).
  final bool inRange;
  final VoidCallback onTap;

  /// The face of the key: with its 2 px edge the key is 44, the smallest tap area.
  static const double faceHeight = AppSizes.minTouch - AppSizes.edgeTile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final textStyle = theme.textTheme.titleSmall;

    if (!enabled) {
      return Semantics(
        enabled: false,
        label: semanticLabel,
        excludeSemantics: true,
        child: SizedBox(
          height: faceHeight + AppSizes.edgeTile,
          child: Center(
            child: Text(
              text,
              maxLines: 1,
              style: textStyle?.copyWith(
                color: colors.onDisabled,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    final (Color face, Color edge, Color? border, Color color) = selected
        ? (colors.primaryFill, colors.primaryEdge, null, colors.onSuccess)
        : current
        ? (
            colors.primarySoft,
            colors.selectedBorder,
            colors.selectedBorder,
            colors.primaryText,
          )
        : inRange
        ? (colors.primarySoft, colors.selectedBorder, null, colors.primaryText)
        : (
            colors.secondaryFill,
            colors.secondaryEdge,
            null,
            alert ? colors.errorText : theme.colorScheme.onSurface,
          );

    final label = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: textStyle?.copyWith(
        color: color,
        fontWeight: selected || current || inRange
            ? FontWeight.w800
            : FontWeight.w700,
      ),
    );

    return EdgePressable(
      onTap: () {
        onTap();
        AppSounds.play(AppSound.tap);
      },
      face: face,
      edge: edge,
      border: border,
      borderRadius: AppRadius.keyBorder,
      selected: selected,
      semanticLabel: semanticLabel,
      child: SizedBox(
        height: faceHeight,
        child: Center(
          child: switch (caption) {
            null => label,
            // A big system font shrinks to the key instead of running out of it.
            final caption => FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  label,
                  Text(
                    caption,
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(color: color),
                  ),
                ],
              ),
            ),
          },
        ),
      ),
    );
  }
}
