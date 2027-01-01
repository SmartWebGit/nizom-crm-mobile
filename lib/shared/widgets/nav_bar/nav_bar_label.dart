import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';

/// Name of the active section: rises into place while its color fades in (no offscreen `Opacity`
/// layer). Its line is always [heightOf] tall, also with Tajik letters from the fallback font.
class NavBarLabel extends StatelessWidget {
  const NavBarLabel({super.key, required this.text, required this.activeness});

  final String text;
  final double activeness;

  /// Line height at the normal text size.
  static const double baseHeight = 16;

  /// How far (dp) it rises.
  static const double _rise = 4;

  static TextScaler _scaler(BuildContext context) =>
      MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: AppNavBar.maxLabelScale);

  static double heightOf(BuildContext context) =>
      _scaler(context).scale(baseHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final alpha = activeness.clamp(0.0, 1.0);
    final style = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: alpha),
      fontWeight: FontWeight.w700,
    );
    return Transform.translate(
      offset: Offset(0, _rise * (1 - alpha)),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        textScaler: _scaler(context),
        strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
        style: style,
      ),
    );
  }
}
