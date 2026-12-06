import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/brand_mark.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';

/// Shown while the saved token is read at start-up; the router leaves it on its own. Usually it is
/// on screen for a blink, so it has no spinner (a spinner that flashes for a moment looks like a
/// glitch): the logo and the name softly appear and that is all.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: FadeSlideIn(
          index: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandMark(size: 96),
              const SizedBox(height: AppSpacing.s4),
              Text(
                context.l10n.appName,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
