import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/mentor_conflict.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/mentor_conflict_dialog.dart';

const _conflict = MentorConflict(
  date: '2026-11-05T00:00:00Z',
  mentorName: 'Рахимова М.',
  groupName: 'Кластер 5 — Химия (гр. Б)',
  startTime: '14:00:00',
  endTime: '15:30:00',
);

Widget _host(void Function(bool) onResult) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: AppLocales.ru,
    supportedLocales: AppLocales.supported,
    localizationsDelegates: AppLocales.delegates,
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async {
              final save = await showMentorConflictDialog(
                context,
                conflicts: const [_conflict],
              );
              onResult(save);
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the clash and returns true on "Save anyway"', (
    tester,
  ) async {
    final results = <bool>[];
    await tester.pumpWidget(_host(results.add));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('05.11.2026 · 14:00–15:30'), findsOneWidget);
    expect(find.text('Кластер 5 — Химия (гр. Б)'), findsOneWidget);

    await tester.tap(find.text('Всё равно сохранить'));
    await tester.pumpAndSettle();

    expect(results, [true]);
  });

  testWidgets('returns false on cancel', (tester) async {
    final results = <bool>[];
    await tester.pumpWidget(_host(results.add));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();

    expect(results, [false]);
  });
}
