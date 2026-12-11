import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/send_with_mentor_conflict.dart';

const _conflictError = ApiException(
  kind: ApiErrorKind.unknown,
  statusCode: 409,
  code: 'MENTOR_TIME_CONFLICT',
  serverMessage: 'Учитель занят',
  data: {
    'mentorConflicts': [
      {
        'date': '2026-11-05T00:00:00Z',
        'mentorName': 'Рахимова М.',
        'groupName': 'Кластер 5 — Химия (гр. Б)',
        'startTime': '14:00:00',
        'endTime': '15:30:00',
      },
    ],
  },
);

Widget _host(Future<void> Function(BuildContext context) onOpen) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: AppLocales.ru,
    supportedLocales: AppLocales.supported,
    localizationsDelegates: AppLocales.delegates,
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => onOpen(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('sends again with the confirmation when the user confirms', (
    tester,
  ) async {
    final calls = <bool>[];
    final results = <String?>[];

    Future<String> send({required bool confirmMentorConflict}) async {
      calls.add(confirmMentorConflict);
      if (!confirmMentorConflict) throw _conflictError;
      return 'saved';
    }

    await tester.pumpWidget(
      _host((context) async {
        results.add(await sendWithMentorConflictCheck(context, send));
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Кластер 5 — Химия (гр. Б)'), findsOneWidget);

    await tester.tap(find.text('Всё равно сохранить'));
    await tester.pumpAndSettle();

    expect(calls, [false, true]);
    expect(results, ['saved']);
  });

  testWidgets('does not send again when the user declines', (tester) async {
    final calls = <bool>[];
    final results = <String?>[];

    Future<String> send({required bool confirmMentorConflict}) async {
      calls.add(confirmMentorConflict);
      throw _conflictError;
    }

    await tester.pumpWidget(
      _host((context) async {
        results.add(await sendWithMentorConflictCheck(context, send));
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();

    expect(calls, [false]);
    expect(results, [null]);
  });

  testWidgets(
    'a busy classroom asks too and shows the server list of the clashes',
    (tester) async {
      final calls = <bool>[];

      Future<String> send({required bool confirmMentorConflict}) async {
        calls.add(confirmMentorConflict);
        if (!confirmMentorConflict) {
          throw const ApiException(
            kind: ApiErrorKind.unknown,
            statusCode: 409,
            code: 'CLASSROOM_TIME_CONFLICT',
            serverMessage: 'English A1 (09:00–10:30)',
          );
        }
        return 'saved';
      }

      await tester.pumpWidget(
        _host((context) => sendWithMentorConflictCheck(context, send)),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Аудитория занята в это время'), findsOneWidget);
      expect(find.text('English A1 (09:00–10:30)'), findsOneWidget);

      await tester.tap(find.text('Всё равно сохранить'));
      await tester.pumpAndSettle();
      expect(calls, [false, true]);
    },
  );
}
