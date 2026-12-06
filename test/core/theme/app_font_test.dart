import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/theme/app_typography.dart';

import '../../support/app_fonts.dart';

double _width(
  String text, {
  required String family,
  List<String>? fallback,
  FontWeight weight = FontWeight.w600,
}) {
  final builder = ui.ParagraphBuilder(ui.ParagraphStyle())
    ..pushStyle(
      ui.TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontSize: 100,
        fontWeight: weight,
      ),
    )
    ..addText(text);
  final paragraph = builder.build()
    ..layout(const ui.ParagraphConstraints(width: 5000));
  return paragraph.longestLine;
}

void main() {
  setUpAll(loadAppFonts);

  test('every text style is Manrope with Onest as the fallback', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final styles = [
        theme.textTheme.titleLarge,
        theme.textTheme.titleSmall,
        theme.textTheme.bodyMedium,
        theme.textTheme.labelSmall,
        theme.appBarTheme.titleTextStyle,
      ];
      for (final style in styles) {
        expect(style?.fontFamily, 'Manrope');
        expect(style?.fontFamilyFallback, ['Onest']);
      }
    }
  });

  test('Tajik letters that Manrope lacks are drawn with Onest', () {
    const letters = 'ӣӯқғҳҷӢӮҚҒҲҶ';
    expect(
      _width(
        letters,
        family: AppTypography.fontFamily,
        fallback: AppTypography.fontFamilyFallback,
      ),
      _width(letters, family: 'Onest'),
    );
  });

  test('the variable Manrope file follows the font weight', () {
    const text = 'Мои группы 128';
    expect(
      _width(text, family: 'Manrope', weight: FontWeight.w800),
      greaterThan(_width(text, family: 'Manrope', weight: FontWeight.w500)),
    );
  });
}
