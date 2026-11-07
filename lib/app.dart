import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/router/app_router.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';

class NizomApp extends ConsumerWidget {
  const NizomApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocales.supported,
      localizationsDelegates: AppLocales.delegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
