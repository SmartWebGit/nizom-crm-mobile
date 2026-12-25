import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/platform/phone_dialer.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/login_help_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

void main() {
  String? copied;

  setUp(() => copied = null);

  void mockClipboard(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
  }

  testWidgets('hides the call button when no support phone is set', (
    tester,
  ) async {
    await pumpApp(tester, const LoginHelpSheet(phone: '   '));

    expect(find.text(_l10n.authHelpBody), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets('hides the call button for placeholders and malformed values', (
    tester,
  ) async {
    for (final invalid in [
      '—',
      'none',
      'N/A',
      'tel:+992900112233',
      '+992 90 *** ** **',
      '+992900112233 доб. 1',
    ]) {
      await pumpApp(tester, LoginHelpSheet(phone: invalid));
      expect(
        find.byType(AppButton),
        findsNothing,
        reason: 'expected "$invalid" to hide the call button',
      );
    }
  });

  testWidgets('shows the call button and ignores rapid double taps', (
    tester,
  ) async {
    mockClipboard(tester);
    final dialed = <String>[];
    final completer = Completer<bool>();
    const phone = '+992900112233';

    await pumpApp(
      tester,
      const LoginHelpSheet(phone: ' $phone '),
      overrides: [
        phoneDialerProvider.overrideWithValue((number) {
          dialed.add(number);
          return completer.future;
        }),
      ],
    );

    final buttonLabel = '${_l10n.phoneCallTooltip} · ${formatPhone(phone)}';
    expect(find.text(buttonLabel), findsOneWidget);

    await tester.tap(find.text(buttonLabel));
    await tester.pump();
    await tester.tap(find.text(buttonLabel), warnIfMissed: false);
    await tester.pump();

    expect(dialed, [phone]);
    completer.complete(true);
    await tester.pumpAndSettle();
    expect(copied, isNull);
  });

  testWidgets('shows fallback toast over the open sheet when dialing fails', (
    tester,
  ) async {
    mockClipboard(tester);
    const phone = '+992900112233';

    await tester.pumpWidget(
      ProviderScope(
        overrides: [phoneDialerProvider.overrideWithValue((_) async => false)],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ru'),
          supportedLocales: AppLocales.supported,
          localizationsDelegates: AppLocales.delegates,
          builder: (context, child) =>
              AppToastHost(child: child ?? const SizedBox.shrink()),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => LoginHelpSheet.show(context, phone: phone),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final buttonLabel = '${_l10n.phoneCallTooltip} · ${formatPhone(phone)}';
    await tester.tap(find.text(buttonLabel));
    await tester.pumpAndSettle();

    expect(copied, phone);
    expect(
      find.text(_l10n.phoneCallFailedCopied(formatPhone(phone))),
      findsOneWidget,
    );
    // Sheet stays open beneath the toast.
    expect(find.text(_l10n.authHelpBody), findsOneWidget);
  });
}
