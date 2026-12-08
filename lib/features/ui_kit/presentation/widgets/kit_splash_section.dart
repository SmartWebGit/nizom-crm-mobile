import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/brand_splash.dart';

/// The splash logo (`BrandSplash`) and a button that plays it again, so the animation can be
/// watched without restarting the app.
class KitSplashSection extends StatefulWidget {
  const KitSplashSection({super.key});

  @override
  State<KitSplashSection> createState() => _KitSplashSectionState();
}

class _KitSplashSectionState extends State<KitSplashSection> {
  /// A new key builds a new logo, which plays from the start.
  int _run = 0;

  @override
  Widget build(BuildContext context) {
    return KitSection(
      title: 'Splash logo',
      children: [
        Center(
          child: BrandSplash(key: ValueKey(_run), onFinished: () {}),
        ),
        AppButton(
          label: 'Play again',
          size: AppButtonSize.medium,
          variant: AppButtonVariant.outline,
          onPressed: () => setState(() => _run++),
        ),
      ],
    );
  }
}
