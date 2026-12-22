import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/app.dart';
import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/monitoring/error_reporting.dart';
import 'package:nizom_crm_mobile/core/settings/language_refetch.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/utils/provider_retry.dart';
import 'package:nizom_crm_mobile/features/notifications/data/firebase_push_messaging.dart';
import 'package:nizom_crm_mobile/features/notifications/data/push_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lets the release build subset every Lucide font, not only the regular one (does nothing at run time).
  LucideIcons.forceCompileTimeTreeShaking();

  if (!Env.isConfigured) {
    // Developer-only message (no l10n yet: the app cannot start without the server address).
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'API_URL is not set.\nRun with --dart-define=API_URL=<server url>',
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  // Interface sounds load behind the first frame; until then a sound is just skipped.
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => unawaited(AppSounds.init()),
  );
  // Push (Firebase): without it (no Google services, a failed start) the app works, only silent.
  final push = await FirebasePushMessaging.start();
  // Crashes go to Sentry when the build has SENTRY_DSN; without it the app just runs.
  final languageRefetch = LanguageRefetch();
  await runWithErrorReporting(
    () async => runApp(
      ProviderScope(
        retry: noProviderRetry,
        observers: [languageRefetch],
        overrides: [
          languageRefetchProvider.overrideWithValue(languageRefetch),
          sharedPreferencesProvider.overrideWithValue(prefs),
          if (push != null) pushMessagingProvider.overrideWithValue(push),
        ],
        child: const NizomApp(),
      ),
    ),
  );
}
