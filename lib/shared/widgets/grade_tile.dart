import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/shared/widgets/dashed_border.dart';

/// Grade of one student in a journal row (52 × 44): the number, with the bonus points as a small
/// badge on the corner. `grade == null` draws an empty tile (dashed outline and a dash): the
/// student is absent or not marked yet. The scale is 0–100, bonus 0–30 (`api/journal.md`).
class GradeTile extends StatelessWidget {
  const GradeTile({
    super.key,
    required this.grade,
    this.bonus,
    required this.onTap,
  });

  final num? grade;

  /// Bonus points; `null` or `0` shows no badge.
  final num? bonus;

  /// `null` makes the tile read-only.
  final VoidCallback? onTap;

  static const double width = 52;
  static const double height = 44;
  static const double _radius = 10;

  static String _format(num value) =>
      value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final value = grade;
    final bonusValue = bonus;
    final isDark = theme.brightness == Brightness.dark;

    final Widget body = value == null
        ? DashedBorder(
            color: colors.inputBorder,
            radius: _radius,
            child: Center(
              child: Container(
                width: 12,
                height: 2,
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          )
        : Center(
            child: Text(
              _format(value),
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          );

    final tile = Material(
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: value == null
            ? BorderSide.none
            : BorderSide(color: colors.inputBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        enableFeedback: false,
        onTap: onTap,
        child: SizedBox(width: width, height: height, child: body),
      ),
    );

    final violet = colors.subject(1);
    return Semantics(
      button: onTap != null,
      label: context.l10n.gradeLabel,
      value: value == null ? null : _format(value),
      excludeSemantics: true,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          tile,
          if (value != null && bonusValue != null && bonusValue > 0)
            Positioned(
              top: -8,
              right: -6,
              child: Container(
                height: 18,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: isDark ? violet.color : violet.text,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  '+${_format(bonusValue)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 18 / 12,
                    color: isDark ? scheme.surface : Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
