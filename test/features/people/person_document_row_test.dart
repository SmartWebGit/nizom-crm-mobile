import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_document_row.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/test_app.dart';

void main() {
  final l10n = AppLocalizationsRu();
  Future<Uint8List> nothing() async => Uint8List(0);

  testWidgets('a stored file shows its kind and "Open"', (tester) async {
    await pumpApp(
      tester,
      PersonDocumentRow(
        personId: 7,
        path: '/uploads/documents/Diplom.PDF',
        load: nothing,
        onUpload: () {},
      ),
    );
    expect(find.text('PDF'), findsOneWidget);
    expect(find.text(l10n.actionOpen), findsOneWidget);
    expect(find.text(l10n.photoUpload), findsNothing);
  });

  testWidgets('a file of an unknown kind is only "uploaded"', (tester) async {
    await pumpApp(
      tester,
      PersonDocumentRow(personId: 7, path: '/uploads/scan', load: nothing),
    );
    expect(find.text(l10n.mentorDocumentUploaded), findsOneWidget);
  });

  testWidgets('without a file: upload for those who may, a word for others', (
    tester,
  ) async {
    var uploads = 0;
    await pumpApp(
      tester,
      PersonDocumentRow(
        personId: 7,
        path: null,
        load: nothing,
        onUpload: () => uploads++,
      ),
    );
    expect(find.text(l10n.mentorDocumentNone), findsOneWidget);
    await tester.tap(find.text(l10n.photoUpload));
    expect(uploads, 1);

    await pumpApp(
      tester,
      PersonDocumentRow(personId: 7, path: null, load: nothing),
    );
    expect(find.text(l10n.mentorDocumentNone), findsOneWidget);
    expect(find.text(l10n.photoUpload), findsNothing);
  });

  testWidgets('a pause locks the upload, a stored file still opens', (
    tester,
  ) async {
    bool locked() => tester.widget<AppButton>(find.byType(AppButton)).locked;

    var uploads = 0;
    await pumpApp(
      tester,
      PersonDocumentRow(
        personId: 7,
        path: null,
        load: nothing,
        onUpload: () => uploads++,
        uploadLocked: true,
      ),
    );
    expect(locked(), isTrue);
    await tester.tap(find.text(l10n.photoUpload));
    await tester.pump(const Duration(seconds: 1));
    expect(uploads, 0);

    await pumpApp(
      tester,
      PersonDocumentRow(
        personId: 7,
        path: '/uploads/a.pdf',
        load: nothing,
        uploadLocked: true,
      ),
    );
    expect(locked(), isFalse);
  });

  testWidgets('a double tap asks once, a failure is said', (tester) async {
    final answer = Completer<Uint8List>();
    var asked = 0;
    await pumpApp(
      tester,
      PersonDocumentRow(
        personId: 7,
        path: '/uploads/a.pdf',
        load: () {
          asked++;
          return answer.future;
        },
      ),
    );
    final open = find.text(l10n.actionOpen);
    await tester.tap(open);
    await tester.pump();
    await tester.tap(open, warnIfMissed: false);
    expect(asked, 1);

    answer.completeError(const ApiException(kind: ApiErrorKind.unknown));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(l10n.mentorDocumentOpenError), findsOneWidget);
  });
}
