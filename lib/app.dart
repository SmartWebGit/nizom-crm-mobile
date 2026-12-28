import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/app/app_sound_events.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/router/app_router.dart';
import 'package:nizom_crm_mobile/core/settings/language_refetch.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/push_controller.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_back_guard.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_gate.dart';

class NizomApp extends ConsumerWidget {
  const NizomApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Push lives as long as the app: registration, channels, taps (it never changes the value).
    ref.watch(pushControllerProvider);
    // Builds the "Sounds" setting, which tells AppSounds how much to play.
    ref.watch(soundsLevelProvider);
    listenSoundEvents(ref);
    // Server texts come in the request's language, so a switch loads the data again.
    ref.listen(
      localeProvider,
      (_, _) => ref
          .read(languageRefetchProvider)
          .refetch(ProviderScope.containerOf(context, listen: false)),
    );
    return OfflineBackGuard(
      child: MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ref.watch(themeModeProvider),
        locale: ref.watch(localeProvider),
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        routerConfig: ref.watch(routerProvider),
        // Toasts appear where the finger was (DESIGN.md, "AppToast"): the host sees every tap.
        builder: (context, child) => AppToastHost(
          child: OfflineGate(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}
