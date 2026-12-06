import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';

/// WCAG contrast of two opaque colors.
double _contrast(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

/// A translucent [top] drawn over an opaque [bottom].
Color _over(Color top, Color bottom) => Color.alphaBlend(top, bottom);

void main() {
  for (final entry in {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
  }.entries) {
    group('contrast (${entry.key})', () {
      final theme = entry.value;
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>()!;
      const aa = 4.5;

      test('badge text on its soft plate (all tones) and the female badge', () {
        for (final tone in AppTone.values) {
          final soft = colors.soft(tone);
          expect(
            _contrast(soft.foreground, soft.background),
            greaterThanOrEqualTo(aa),
            reason: '$tone badge',
          );
        }
        final female = _over(colors.tinted(colors.female), colors.card);
        expect(_contrast(colors.femaleText, female), greaterThanOrEqualTo(aa));
      });

      test('initials on every avatar pair', () {
        for (final pair in colors.avatars) {
          expect(
            _contrast(pair.foreground, pair.background),
            greaterThanOrEqualTo(aa),
          );
        }
      });

      test('text and icons on the button faces', () {
        for (final face in [
          colors.primaryFill,
          colors.successFill,
          colors.errorFill,
          colors.neutral,
        ]) {
          expect(_contrast(colors.onSuccess, face), greaterThanOrEqualTo(aa));
        }
        expect(
          _contrast(colors.onWarning, colors.warningFill),
          greaterThanOrEqualTo(aa),
        );
        expect(
          _contrast(scheme.onSurface, colors.secondaryFill),
          greaterThanOrEqualTo(aa),
        );
      });

      test('hero card: text on the face, on a plate and on an inset', () {
        final face = colors.primaryFill;
        final onFace = colors.onSuccess;
        expect(_contrast(onFace, face), greaterThanOrEqualTo(aa));
        expect(
          _contrast(onFace, colors.heroPlate(face)),
          greaterThanOrEqualTo(aa),
        );
        expect(
          _contrast(onFace, colors.heroInset(face)),
          greaterThanOrEqualTo(aa),
        );
      });

      test('row states: title on every tile face', () {
        for (final state in TileState.values) {
          final tile = colors.tile(state);
          expect(
            _contrast(tile.text ?? scheme.onSurface, tile.fill),
            greaterThanOrEqualTo(aa),
            reason: '$state row',
          );
        }
        expect(
          _contrast(colors.warningText, colors.attentionFill),
          greaterThanOrEqualTo(aa),
        );
        expect(
          _contrast(colors.errorText, colors.fieldErrorFill),
          greaterThanOrEqualTo(aa),
        );
      });

      test('status icons and bars on the card at least 3:1', () {
        for (final icon in [
          colors.success,
          colors.warning,
          scheme.error,
          colors.neutral,
        ]) {
          expect(_contrast(icon, colors.card), greaterThanOrEqualTo(3.0));
        }
      });

      test('toast: text and action on the plate, icons at least 3:1', () {
        final plate = scheme.inverseSurface;
        expect(
          _contrast(scheme.onInverseSurface, plate),
          greaterThanOrEqualTo(aa),
        );
        expect(
          _contrast(scheme.inversePrimary, plate),
          greaterThanOrEqualTo(aa),
        );
        for (final icon in [
          colors.snackSuccess,
          colors.snackError,
          colors.snackWarning,
          colors.snackInfo,
        ]) {
          expect(_contrast(icon, plate), greaterThanOrEqualTo(3.0));
        }
      });

      test('dialog title and text on the dialog (card color)', () {
        final dialog = theme.dialogTheme.backgroundColor!;
        expect(_contrast(scheme.onSurface, dialog), greaterThanOrEqualTo(aa));
        expect(
          _contrast(scheme.onSurfaceVariant, dialog),
          greaterThanOrEqualTo(aa),
        );
      });

      test('skeleton block contrast at 50% pulse phase is at least 1.2 on surface and card', () {
        for (final background in [scheme.surface, scheme.surfaceContainer]) {
          final blended = _over(
            colors.skeleton.withValues(alpha: 0.5),
            background,
          );
          expect(
            _contrast(blended, background),
            greaterThanOrEqualTo(1.2),
            reason: 'skeleton 50% phase over $background',
          );
        }
      });

      test(
        'secondary text on the screen, the card and the muted background',
        () {
          for (final background in [
            scheme.surface,
            scheme.surfaceContainer,
            colors.muted,
            colors.track,
          ]) {
            expect(
              _contrast(scheme.onSurfaceVariant, background),
              greaterThanOrEqualTo(aa),
            );
          }
        },
      );

      test('accent text on the screen and on the soft plate', () {
        expect(
          _contrast(colors.primaryText, scheme.surface),
          greaterThanOrEqualTo(aa),
        );
        expect(
          _contrast(colors.primaryText, colors.primarySoft),
          greaterThanOrEqualTo(aa),
        );
      });

      test('subject text on a 16% tint of the subject color', () {
        for (final subject in colors.subjects) {
          final background = _over(
            subject.color.withValues(alpha: 0.16),
            scheme.surfaceContainer,
          );
          expect(_contrast(subject.text, background), greaterThanOrEqualTo(aa));
        }
      });
    });
  }
}
