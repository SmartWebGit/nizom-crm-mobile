import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';

/// Name of the active section: rises into place while it fades in. Its line is always
/// [heightOf] tall, also with the Tajik letters that come from the fallback font.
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
    final style = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.w700,
    );
    return Transform.translate(
      offset: Offset(0, _rise * (1 - activeness)),
      child: Opacity(
        opacity: activeness,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          textScaler: _scaler(context),
          strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
          style: style,
        ),
      ),
    );
  }
}
