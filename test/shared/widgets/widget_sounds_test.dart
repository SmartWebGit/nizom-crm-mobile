import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';

import '../../support/test_app.dart';

/// Which sound each shared widget plays (DESIGN.md, "Движение, вибро и звук").
void main() {
  late List<String> played;

  setUp(() {
    played = AppSounds.debugPlayed = [];
    AppSounds.level = SoundLevel.all;
  });
  tearDown(() {
    AppSounds.debugPlayed = null;
    AppSounds.level = SoundLevel.off;
  });

  testWidgets('a new segment selects; the current one is silent', (
    tester,
  ) async {
    await pumpApp(
      tester,
      AppSegmented<int>(
        segments: const [
          AppSegment(value: 1, label: 'One'),
          AppSegment(value: 2, label: 'Two'),
        ],
        selected: 1,
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('One'));
    await tester.tap(find.text('Two'));
    expect(played, ['select']);
  });

  testWidgets('an attendance key checks', (tester) async {
    await pumpApp(
      tester,
      StatusKey(
        status: AttendanceStatus.present,
        selected: false,
        onTap: () {},
      ),
    );
    await tester.tap(find.byType(StatusKey));
    expect(played, ['check']);
  });

  testWidgets('a stepper key steps', (tester) async {
    await pumpApp(tester, AppStepper(value: 2, onChanged: (_) {}));
    await tester.tap(find.byIcon(LucideIcons.plus));
    expect(played, ['progress-step']);
  });

  testWidgets('an info toast informs, a neutral one is silent', (tester) async {
    await pumpApp(tester, const SizedBox());
    AppToast.show('Info');
    AppToast.show('Neutral', kind: AppTone.neutral);
    expect(played, ['info']);
  });

  testWidgets('a sheet: open, close when dismissed, silent when answered', (
    tester,
  ) async {
    late BuildContext context;
    await pumpApp(
      tester,
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );

    unawaited(showAppSheet<bool>(context, builder: (_) => const Text('Sheet')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(played, ['open', 'close']);

    played.clear();
    unawaited(
      showAppSheet<bool>(
        context,
        builder: (sheet) => TextButton(
          onPressed: () => Navigator.of(sheet).pop(true),
          child: const Text('Save'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(played, ['open']);
  });

  testWidgets('important only: the choice is silent, the toast is heard', (
    tester,
  ) async {
    AppSounds.level = SoundLevel.important;
    await pumpApp(tester, const SizedBox());
    AppSounds.select();
    AppToast.show('Saved', kind: AppTone.success);
    expect(played, ['success']);
  });
}
