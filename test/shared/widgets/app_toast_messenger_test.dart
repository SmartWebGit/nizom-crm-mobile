import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

late ScaffoldMessengerState _messenger;

Widget _host({ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    home: Scaffold(
      body: Builder(
        builder: (context) {
          _messenger = ScaffoldMessenger.of(context);
          return const SizedBox.expand();
        },
      ),
    ),
  );
}

void main() {
  testWidgets('success shows a check icon and the message', (tester) async {
    await tester.pumpWidget(_host());
    _messenger.showSuccess('Saved');
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);
    expect(find.byIcon(LucideIcons.circleCheck), findsOneWidget);
  });

  testWidgets('error and info have their own icons', (tester) async {
    await tester.pumpWidget(_host(theme: AppTheme.dark));
    _messenger.showError('No internet');
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.circleAlert), findsOneWidget);

    _messenger.showInfo('Code sent');
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.info), findsOneWidget);
  });

  testWidgets('a new message replaces the one on screen', (tester) async {
    await tester.pumpWidget(_host());
    _messenger.showSuccess('First');
    await tester.pumpAndSettle();
    _messenger.showError('Second');
    await tester.pumpAndSettle();

    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
  });
}
