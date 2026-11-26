import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/attendance_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/hero_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/lesson_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

Widget _wrap(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    locale: const Locale('ru'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  );
}

void main() {
  group('AppButton', () {
    testWidgets(
      'face height of its size plus the edge; small keeps a 44 tap area',
      (tester) async {
        for (final size in AppButtonSize.values) {
          await tester.pumpWidget(
            _wrap(AppButton(label: 'Go', onPressed: () {}, size: size)),
          );
          final drawn = size.height + AppSizes.edge;
          final expected = drawn < AppSizes.minTouch
              ? AppSizes.minTouch
              : drawn;
          expect(tester.getSize(find.byType(AppButton)).height, expected);
          expect(tester.getSize(find.byType(EdgePressable)).height, drawn);
        }
      },
    );

    testWidgets('a press moves the face down onto the edge, then back', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(AppButton(label: 'Go', onPressed: () => taps++)),
      );
      final faceTop = tester.getTopLeft(find.text('Go')).dy;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Go')),
      );
      await tester.pump();
      await tester.pump(AppMotion.press);
      expect(tester.getTopLeft(find.text('Go')).dy, faceTop + AppSizes.edge);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Go')).dy, faceTop);
      expect(taps, 1);
    });

    testWidgets('does not call onPressed while loading', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(AppButton(label: 'Save', onPressed: () => taps++, loading: true)),
      );
      await tester.tap(find.byType(AppButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('shows a spinner and hides the label while loading', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(AppButton(label: 'Save', onPressed: () {}, loading: true)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final labelOpacity = tester.widget<AnimatedOpacity>(
        find.ancestor(
          of: find.text('Save'),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(labelOpacity.opacity, 0);
    });

    testWidgets('locked: grey with a lock, a tap does not run the action', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(AppButton(label: 'Save', onPressed: () => taps++, locked: true)),
      );
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      final face = tester.widget<EdgePressable>(find.byType(EdgePressable));
      expect(face.face, AppColors.light.disabledFill);
      await tester.tap(find.byType(AppButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('variants use their face and edge colors', (tester) async {
      const expected = {
        AppButtonVariant.primary: (Color(0xFF2563EB), Color(0xFF1E4BB8)),
        AppButtonVariant.success: (Color(0xFF15803D), Color(0xFF0F6A32)),
        AppButtonVariant.danger: (Color(0xFFDC2626), Color(0xFFA51B1B)),
      };
      for (final MapEntry(key: variant, value: (face, edge))
          in expected.entries) {
        await tester.pumpWidget(
          _wrap(AppButton(label: 'Go', onPressed: () {}, variant: variant)),
        );
        final pressable = tester.widget<EdgePressable>(
          find.byType(EdgePressable),
        );
        expect(pressable.face, face);
        expect(pressable.edge, edge);
      }
    });
  });

  group('StatusBadge', () {
    testWidgets('is 24 high and shows its label', (tester) async {
      await tester.pumpWidget(
        _wrap(const StatusBadge(label: 'Paid', tone: StatusTone.success)),
      );
      expect(find.text('Paid'), findsOneWidget);
      expect(tester.getSize(find.byType(StatusBadge)).height, 24);
    });
  });

  group('AttendanceChip', () {
    testWidgets('shows "Mark" when not marked and reports taps', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(AttendanceChip(status: null, onTap: () => taps++)),
      );
      expect(find.text('Отметить'), findsOneWidget);
      await tester.tap(find.byType(AttendanceChip));
      expect(taps, 1);
    });

    testWidgets('shows the label of each status', (tester) async {
      const expected = {
        AttendanceStatus.present: 'Был',
        AttendanceStatus.absent: 'Не был',
        AttendanceStatus.late: 'Опоздал',
        AttendanceStatus.excused: 'Уваж.',
      };
      for (final entry in expected.entries) {
        await tester.pumpWidget(
          _wrap(AttendanceChip(status: entry.key, onTap: () {})),
        );
        expect(find.text(entry.value), findsOneWidget);
      }
    });

    testWidgets('is 40 high and 112 wide, in the dark theme too', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          AttendanceChip(status: AttendanceStatus.late, onTap: () {}),
          theme: AppTheme.dark,
        ),
      );
      expect(tester.getSize(find.byType(AttendanceChip)), const Size(112, 40));
    });
  });

  group('GradeTile', () {
    testWidgets('shows the grade and the bonus badge', (tester) async {
      await tester.pumpWidget(
        _wrap(GradeTile(grade: 85, bonus: 5, onTap: () {})),
      );
      expect(find.text('85'), findsOneWidget);
      expect(find.text('+5'), findsOneWidget);
    });

    testWidgets('shows no bonus badge for 0 and no number when empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(GradeTile(grade: 90, bonus: 0, onTap: () {})),
      );
      expect(find.text('+0'), findsNothing);

      await tester.pumpWidget(
        _wrap(GradeTile(grade: null, bonus: 5, onTap: () {})),
      );
      expect(find.text('+5'), findsNothing);
    });

    testWidgets('keeps one decimal for a fractional grade', (tester) async {
      await tester.pumpWidget(_wrap(GradeTile(grade: 87.5, onTap: () {})));
      expect(find.text('87.5'), findsOneWidget);
    });
  });

  group('LessonCard', () {
    testWidgets('shows time, title and subtitle and reports taps', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 360,
            child: LessonCard(
              start: '14:00',
              end: '15:30',
              title: 'English B1',
              subtitle: 'Саидов Азиз · Каб. 201',
              subject: AppColors.light.subject(0),
              highlighted: true,
              onTap: () => taps++,
            ),
          ),
        ),
      );
      expect(find.text('14:00'), findsOneWidget);
      expect(find.text('15:30'), findsOneWidget);
      expect(find.text('English B1'), findsOneWidget);
      expect(find.text('Саидов Азиз · Каб. 201'), findsOneWidget);
      await tester.tap(find.byType(LessonCard));
      expect(taps, 1);
    });
  });

  group('HeroCard', () {
    testWidgets('shows the title, pills and meta', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 360,
            child: HeroCard(
              title: 'English B1',
              pills: ['Сегодня · 14:00–15:30', 'через 40 мин'],
              meta: [
                HeroMeta(icon: Icons.person_outline, text: 'Саидов Азиз'),
                HeroMeta(icon: Icons.meeting_room_outlined, text: 'Каб. 201'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('English B1'), findsOneWidget);
      expect(find.text('через 40 мин'), findsOneWidget);
      expect(find.text('Каб. 201'), findsOneWidget);
    });
  });

  group('AppSegmented', () {
    testWidgets('reports the tapped segment', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 360,
            child: AppSegmented<String>(
              segments: const [
                AppSegment(value: 'ru', label: 'Русский'),
                AppSegment(value: 'en', label: 'English'),
                AppSegment(value: 'tg', label: 'Тоҷикӣ'),
              ],
              selected: 'ru',
              onChanged: calls.add,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Тоҷикӣ'));
      expect(calls, ['tg']);
    });

    testWidgets('the thumb slides to the new option instead of jumping', (
      tester,
    ) async {
      Widget segmented(String selected) => _wrap(
        SizedBox(
          width: 360,
          child: AppSegmented<String>(
            segments: const [
              AppSegment(value: 'light', label: 'Светлая'),
              AppSegment(value: 'dark', label: 'Тёмная'),
              AppSegment(value: 'auto', label: 'Авто'),
            ],
            selected: selected,
            onChanged: (_) {},
          ),
        ),
      );
      double thumbX() {
        final align = find.byType(AnimatedAlign);
        final box = tester.renderObject<RenderBox>(
          find.descendant(of: align, matching: find.byType(DecoratedBox)),
        );
        return box.localToGlobal(Offset.zero).dx;
      }

      await tester.pumpWidget(segmented('light'));
      final start = thumbX();

      await tester.pumpWidget(segmented('auto'));
      await tester.pump(AppMotion.base ~/ 2);
      final middle = thumbX();
      await tester.pumpAndSettle();
      final end = thumbX();

      expect(middle, greaterThan(start));
      expect(middle, lessThan(end));
    });
  });
}
