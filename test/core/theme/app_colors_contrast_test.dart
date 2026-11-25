import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

      test('status text on its tinted badge background (over the card)', () {
        final pairs = {
          'success': (colors.successText, colors.success),
          'warning': (colors.warningText, colors.warning),
          'error': (colors.errorText, scheme.error),
          'neutral': (colors.neutralText, colors.neutral),
          'info': (colors.primaryText, scheme.primary),
          'male': (colors.primaryText, scheme.primary),
          'female': (colors.femaleText, colors.female),
        };
        for (final MapEntry(key: name, value: (text, base)) in pairs.entries) {
          final background = _over(
            colors.tinted(base),
            scheme.surfaceContainer,
          );
          expect(
            _contrast(text, background),
            greaterThanOrEqualTo(aa),
            reason: '$name badge text',
          );
        }
      });

      test('snack bar: text and action on the plate, icons at least 3:1', () {
        final plate = scheme.inverseSurface;
        expect(
          _contrast(scheme.onInverseSurface, plate),
          greaterThanOrEqualTo(aa),
        );
        expect(
          _contrast(scheme.inversePrimary, plate),
          greaterThanOrEqualTo(aa),
        );
        for (final icon in [colors.snackSuccess, colors.snackError]) {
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
          ]) {
            expect(
              _contrast(scheme.onSurfaceVariant, background),
              greaterThanOrEqualTo(aa),
            );
          }
        },
      );

      test('white text on the button fills', () {
        expect(
          _contrast(scheme.onPrimary, colors.primaryFill),
          greaterThanOrEqualTo(aa),
        );
        expect(
          _contrast(Colors.white, colors.errorFill),
          greaterThanOrEqualTo(aa),
        );
      });

      test('accent text on the screen and on the soft plate', () {
        expect(
          _contrast(colors.primaryText, scheme.surface),
          greaterThanOrEqualTo(aa),
        );
        expect(
          _contrast(
            colors.primaryText,
            _over(colors.primarySoft, scheme.surfaceContainer),
          ),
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
