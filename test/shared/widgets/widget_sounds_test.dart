import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/attendance_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

/// Which sound each shared widget plays (DESIGN.md, "Движение, вибро и звук").
void main() {
  late List<AppSound> played;
  setUp(() => played = recordSounds());

  testWidgets('a new segment is a choice; the current one is silent', (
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
    expect(played, [AppSound.tap]);
  });

  testWidgets('a chip is a choice', (tester) async {
    await pumpApp(
      tester,
      AppChoiceChips<int>(
        label: 'Kind',
        options: const [
          AppSelectOption(value: 1, label: 'One'),
          AppSelectOption(value: 2, label: 'Two'),
        ],
        value: 1,
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('Two'));
    expect(played, [AppSound.tap]);
  });

  group('a mark sounds like itself, so a wrong one is heard', () {
    const sounds = {
      AttendanceStatus.present: AppSound.on,
      AttendanceStatus.late: AppSound.late,
      AttendanceStatus.excused: AppSound.off,
      AttendanceStatus.absent: AppSound.absent,
    };

    testWidgets('in the list of the lesson', (tester) async {
      for (final MapEntry(key: status, value: sound) in sounds.entries) {
        played.clear();
        await pumpApp(
          tester,
          StatusKey(status: status, selected: false, onTap: () {}),
        );
        await tester.tap(find.byType(StatusKey));
        await tester.pumpAndSettle();
        expect(played, [sound], reason: status.name);
      }
    });

    testWidgets('in the sheet of a student', (tester) async {
      for (final MapEntry(key: status, value: sound) in sounds.entries) {
        played.clear();
        await pumpApp(tester, AttendanceChip(status: status, onTap: () {}));
        await tester.tap(find.byType(AttendanceChip));
        await tester.pumpAndSettle();
        expect(played, [sound], reason: status.name);
      }
    });
  });

  testWidgets('a stepper sounds up and down', (tester) async {
    await pumpApp(tester, AppStepper(value: 2, onChanged: (_) {}));
    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(LucideIcons.minus));
    await tester.pumpAndSettle();
    expect(played, [AppSound.up, AppSound.down]);
  });

  testWidgets('a grade at its end makes no step', (tester) async {
    await pumpApp(
      tester,
      GradeStepper(
        value: 5,
        max: 5,
        step: 1,
        onChanged: (_) {},
        onRejected: () {},
        semanticLabel: 'grade',
        decreaseLabel: 'less',
        increaseLabel: 'more',
      ),
    );
    await tester.tap(find.byIcon(LucideIcons.plus), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(played, isEmpty);

    await tester.tap(find.byIcon(LucideIcons.minus));
    await tester.pumpAndSettle();
    expect(played, [AppSound.down]);
  });

  testWidgets('a locked switch: the refusal first, so it hushes the switch', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => AppSwitch(
          value: true,
          onChanged: (_) => ScaffoldMessenger.of(context).showWarning('No'),
        ),
      ),
    );
    await tester.tap(find.byType(AppSwitch));
    await tester.pumpAndSettle();
    // `SoundRules` silences a touch right behind a result.
    expect(played, [AppSound.warning, AppSound.off]);
  });

  group('a toast', () {
    Future<List<AppSound>> show(
      WidgetTester tester,
      AppTone kind, {
      ToastEvent event = ToastEvent.saved,
    }) async {
      await pumpApp(tester, const SizedBox());
      AppToast.show('Toast', kind: kind, event: event);
      return played;
    }

    testWidgets('of success sounds like its event', (tester) async {
      const sounds = {
        ToastEvent.saved: [AppSound.success],
        ToastEvent.removed: [AppSound.removed],
        ToastEvent.lessonDone: [AppSound.lesson],
        ToastEvent.moneyIn: [AppSound.moneyIn],
        ToastEvent.moneyOut: [AppSound.moneyOut],
        // The switch has sounded under the finger.
        ToastEvent.switched: <AppSound>[],
      };
      expect(sounds.keys, ToastEvent.values);
      for (final MapEntry(key: event, value: heard) in sounds.entries) {
        played.clear();
        expect(await show(tester, AppTone.success, event: event), heard);
      }
    });

    testWidgets('of an error and a warning', (tester) async {
      await show(tester, AppTone.error);
      await show(tester, AppTone.warning);
      expect(played, [AppSound.error, AppSound.warning]);
    });

    testWidgets('that only informs is silent', (tester) async {
      await show(tester, AppTone.info);
      await show(tester, AppTone.neutral);
      expect(played, isEmpty);
    });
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
    expect(played, [AppSound.open, AppSound.close]);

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
    expect(played, [AppSound.open]);
  });

  testWidgets('important only: the choice is silent, the toast is heard', (
    tester,
  ) async {
    played = recordSounds(SoundLevel.important);
    await pumpApp(tester, AppStepper(value: 2, onChanged: (_) {}));
    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pumpAndSettle();
    AppToast.show('Saved', kind: AppTone.success);
    expect(played, [AppSound.success]);
  });
}
