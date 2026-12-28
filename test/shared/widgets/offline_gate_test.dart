import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_probe.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_back_guard.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_blocking_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_gate.dart';

final _l10n = AppLocalizationsRu();

void main() {
  testWidgets(
    'blocks taps when offline, preserves typed form input, and resumes automatically',
    (tester) async {
      final onlineStream = StreamController<bool>();
      addTearDown(onlineStream.close);

      var probeAlive = true;
      var buttonTaps = 0;
      final textController = TextEditingController();
      addTearDown(textController.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isOnlineProvider.overrideWith((_) => onlineStream.stream),
            networkProbeProvider.overrideWithValue(() async => probeAlive),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('ru'),
            supportedLocales: AppLocales.supported,
            localizationsDelegates: AppLocales.delegates,
            builder: (context, child) =>
                OfflineGate(child: child ?? const SizedBox.shrink()),
            home: Scaffold(
              body: Column(
                children: [
                  TextField(controller: textController),
                  ElevatedButton(
                    onPressed: () => buttonTaps++,
                    child: const Text('Submit'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      onlineStream.add(true);
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBlockingDialog), findsNothing);

      // Type form text and tap button while online.
      await tester.enterText(find.byType(TextField), 'Student draft');
      await tester.tap(find.text('Submit'));
      await tester.pump();
      expect(buttonTaps, 1);

      // Drop internet for >= 2s -> blocking modal appears.
      probeAlive = false;
      onlineStream.add(false);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBlockingDialog), findsOneWidget);
      expect(find.text(_l10n.offlineModalTitle), findsOneWidget);
      expect(find.text(_l10n.offlineModalBody), findsOneWidget);
      expect(find.text(_l10n.offlineModalRetry), findsOneWidget);

      // Taps on the underlying screen are blocked.
      await tester.tap(find.text('Submit'), warnIfMissed: false);
      await tester.pump();
      expect(buttonTaps, 1);

      // Underlying form state is preserved!
      expect(textController.text, 'Student draft');

      // Reconnect -> modal closes automatically and underlying screen works again.
      probeAlive = true;
      onlineStream.add(true);
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBlockingDialog), findsNothing);
      expect(textController.text, 'Student draft');

      await tester.tap(find.text('Submit'));
      await tester.pump();
      expect(buttonTaps, 2);
    },
  );

  testWidgets(
    'consumes system back button while blocked so underlying routes do not pop',
    (tester) async {
      var routePopped = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isOnlineProvider.overrideWith((_) => Stream.value(false)),
            networkProbeProvider.overrideWithValue(() async => false),
          ],
          child: OfflineBackGuard(
            child: MaterialApp(
              theme: AppTheme.light,
              locale: const Locale('ru'),
              supportedLocales: AppLocales.supported,
              localizationsDelegates: AppLocales.delegates,
              builder: (context, child) =>
                  OfflineGate(child: child ?? const SizedBox.shrink()),
              home: PopScope(
                canPop: false,
                onPopInvokedWithResult: (_, _) => routePopped = true,
                child: const Scaffold(body: Text('Inner screen')),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBlockingDialog), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      // Modal stays open and inner route never received pop.
      expect(find.byType(OfflineBlockingDialog), findsOneWidget);
      expect(routePopped, isFalse);
    },
  );

  testWidgets(
    'retry button shows loading, stays open on failure, and closes on success',
    (tester) async {
      var completer = Completer<bool>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isOnlineProvider.overrideWith((_) => Stream.value(false)),
            networkProbeProvider.overrideWithValue(() => completer.future),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('ru'),
            supportedLocales: AppLocales.supported,
            localizationsDelegates: AppLocales.delegates,
            builder: (context, child) =>
                OfflineGate(child: child ?? const SizedBox.shrink()),
            home: const Scaffold(body: Text('Home')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBlockingDialog), findsOneWidget);

      // First retry fails -> shakes and stays open.
      await tester.tap(find.text(_l10n.offlineModalRetry));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(false);
      await tester.pumpAndSettle();
      expect(find.byType(OfflineBlockingDialog), findsOneWidget);

      // Second retry succeeds -> modal dismisses cleanly.
      completer = Completer<bool>();
      await tester.tap(find.text(_l10n.offlineModalRetry));
      await tester.pump();
      completer.complete(true);
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBlockingDialog), findsNothing);
    },
  );

  testWidgets(
    'renders without overflow on 360x640 at 1.3x text scale across themes and locales',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        for (final locale in AppLocales.supported) {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 640),
                textScaler: TextScaler.linear(1.3),
              ),
              child: MaterialApp(
                theme: theme,
                locale: locale,
                supportedLocales: AppLocales.supported,
                localizationsDelegates: AppLocales.delegates,
                home: Scaffold(
                  body: Center(
                    child: OfflineBlockingDialog(
                      isChecking: false,
                      onRetry: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    },
  );
}
