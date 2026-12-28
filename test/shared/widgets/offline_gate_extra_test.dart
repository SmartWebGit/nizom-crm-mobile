import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_probe.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_back_guard.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_blocking_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_gate.dart';

Widget _app({
  required Widget home,
  required NetworkProbe probe,
  bool online = false,
}) {
  return ProviderScope(
    overrides: [
      isOnlineProvider.overrideWith((_) => Stream.value(online)),
      networkProbeProvider.overrideWithValue(probe),
    ],
    child: OfflineBackGuard(
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ru'),
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        builder: (context, child) =>
            OfflineGate(child: child ?? const SizedBox.shrink()),
        home: home,
      ),
    ),
  );
}

void main() {
  testWidgets('landscape 640x360 at 1.3x text never overflows', (tester) async {
    await tester.binding.setSurfaceSize(const Size(640, 360));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      for (final locale in AppLocales.supported) {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(640, 360),
              textScaler: TextScaler.linear(1.3),
            ),
            child: MaterialApp(
              theme: theme,
              locale: locale,
              supportedLocales: AppLocales.supported,
              localizationsDelegates: AppLocales.delegates,
              home: Scaffold(
                body: OfflineBlockingDialog(isChecking: false, onRetry: () {}),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('keyboard focus cannot reach the screen below while blocked', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      _app(
        probe: () async => false,
        home: Scaffold(body: TextField(focusNode: focus)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBlockingDialog), findsOneWidget);

    focus.requestFocus();
    await tester.pump();
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('predictive back is claimed while blocked', (tester) async {
    await tester.pumpWidget(
      _app(
        probe: () async => false,
        home: const Scaffold(body: Text('x')),
      ),
    );
    await tester.pumpAndSettle();

    final guard = tester.state(find.byType(OfflineBackGuard));
    final handled = (guard as WidgetsBindingObserver).handleStartBackGesture(
      PredictiveBackEvent.fromMap(const <String?, Object?>{
        'touchOffset': <double>[0, 0],
        'progress': 0.0,
        'swipeEdge': 0,
      }),
    );
    expect(handled, isTrue);
  });

  testWidgets('coming back to the app while blocked re-checks the connection', (
    tester,
  ) async {
    var probes = 0;
    var alive = false;
    await tester.pumpWidget(
      _app(
        probe: () async {
          probes++;
          return alive;
        },
        home: const Scaffold(body: Text('x')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBlockingDialog), findsOneWidget);

    alive = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(probes, greaterThan(0));
    expect(find.byType(OfflineBlockingDialog), findsNothing);
  });

  testWidgets('the retry button is dead while the card fades out', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        isOnlineProvider.overrideWith((_) => Stream.value(false)),
        networkProbeProvider.overrideWithValue(() async => true),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ru'),
          supportedLocales: AppLocales.supported,
          localizationsDelegates: AppLocales.delegates,
          builder: (context, child) =>
              OfflineGate(child: child ?? const SizedBox.shrink()),
          home: const Scaffold(body: Text('x')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(container.read(networkGateProvider).isBlocked, isTrue);

    unawaited(container.read(networkGateProvider.notifier).retryNow());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // Mid fade-out: the dialog is still drawn, but nothing in it takes a tap.
    expect(find.byType(OfflineBlockingDialog), findsOneWidget);
    final ignore = tester.widget<IgnorePointer>(
      find
          .ancestor(
            of: find.byType(OfflineBlockingDialog),
            matching: find.byType(IgnorePointer),
          )
          .first,
    );
    expect(ignore.ignoring, isTrue);
    await tester.pumpAndSettle();
  });
}
