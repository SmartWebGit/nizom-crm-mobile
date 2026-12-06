import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

import '../../support/test_app.dart';

void main() {
  const colors = AppColors.light;

  testWidgets('flat square: the size and the icon of the chosen size', (
    tester,
  ) async {
    await pumpApp(
      tester,
      AppIconSquare(
        icon: LucideIcons.plus,
        background: colors.successSoft,
        foreground: colors.successText,
        size: AppIconSquareSize.dense,
      ),
    );
    expect(
      tester.getSize(find.byType(AppIconSquare)),
      const Size.square(AppSizes.iconSquareDense),
    );
    final icon = tester.widget<Icon>(find.byIcon(LucideIcons.plus));
    expect(icon.size, AppIconSquareSize.dense.iconSize);
    expect(icon.color, colors.successText);
    expect(find.byType(EdgePressable), findsNothing);
  });

  testWidgets('with an edge it stands on the edge strip and ignores taps', (
    tester,
  ) async {
    await pumpApp(
      tester,
      AppIconSquare(
        icon: LucideIcons.bookOpen,
        background: colors.warningSoft,
        foreground: colors.warningText,
        edge: colors.attentionBorder,
      ),
    );
    final pressable = tester.widget<EdgePressable>(find.byType(EdgePressable));
    expect(pressable.onTap, isNull);
    expect(pressable.face, colors.warningSoft);
    expect(pressable.edge, colors.attentionBorder);
    // The edge is part of the layout: the square is that much taller.
    expect(
      tester.getSize(find.byType(AppIconSquare)),
      const Size(AppSizes.iconSquare, AppSizes.iconSquare + AppSizes.edgeTile),
    );
  });

  test('every size has an icon smaller than its square', () {
    for (final size in AppIconSquareSize.values) {
      expect(size.iconSize, lessThan(size.dimension), reason: size.name);
    }
  });
}
