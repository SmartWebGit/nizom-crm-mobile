import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/router/splash_done.dart';
import 'package:nizom_crm_mobile/shared/widgets/brand_splash.dart';

/// The first screen of a launch: the Nizom logo assembles itself (about a second) while the saved
/// session is read. The router leaves it when both are done (`splashDoneProvider`). The native
/// launch screen before it is plain background of the same color, so the logo appears only here.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: BrandSplash(
          semanticLabel: context.l10n.appName,
          onFinished: () => ref.read(splashDoneProvider.notifier).markDone(),
        ),
      ),
    );
  }
}
