import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

/// A sheet with one button that sends [request].
class _Probe extends StatefulWidget {
  const _Probe(this.request);

  final Future<void> Function() request;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> with SheetSubmit<_Probe> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (submitting) const Text('sending'),
        if (submitError != null) Text('error: ${submitError!}'),
        TextButton(
          onPressed: () => submitAndClose(widget.request),
          child: const Text('Save'),
        ),
        TextButton(onPressed: clearSubmitError, child: const Text('Edit')),
      ],
    );
  }
}

/// Opens the probe on a route and records what it was closed with.
Future<List<Object?>> _open(
  WidgetTester tester,
  Future<void> Function() request,
) async {
  final results = <Object?>[];
  await pumpApp(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          results.add(
            await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) => Scaffold(body: _Probe(request)),
              ),
            ),
          );
        },
        child: const Text('Open'),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  testWidgets('success closes the sheet with true', (tester) async {
    final played = recordSounds();
    final results = await _open(tester, () async {});
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(_Probe), findsNothing);
    expect(results, [true]);
    // The toast of the caller has the sound of the result.
    expect(played, isEmpty);
  });

  testWidgets('a refusal stays on screen until the person edits', (
    tester,
  ) async {
    final played = recordSounds();
    await _open(tester, () async => throw StateError('refused'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(_Probe), findsOneWidget);
    expect(find.textContaining('error: Bad state: refused'), findsOneWidget);
    expect(played, [AppSound.error]);

    // The same refusal again is heard again, though the plate looks the same.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(played, [AppSound.error, AppSound.error]);

    await tester.tap(find.text('Edit'));
    await tester.pump();
    expect(find.textContaining('error:'), findsNothing);
  });

  testWidgets('a second tap while sending sends nothing', (tester) async {
    final gate = Completer<void>();
    var calls = 0;
    await _open(tester, () {
      calls++;
      return gate.future;
    });
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('sending'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(calls, 1);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(_Probe), findsNothing);
  });
}
