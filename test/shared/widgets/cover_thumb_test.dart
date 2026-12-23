import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_heading.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_thumb.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('without a picture it is the icon square', (tester) async {
    await pumpApp(
      tester,
      const CoverThumb(imageUrl: null, icon: LucideIcons.graduationCap),
    );
    expect(find.byIcon(LucideIcons.graduationCap), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a picture that does not load leaves the icon', (tester) async {
    await pumpApp(
      tester,
      const CoverThumb(
        imageUrl: 'https://test.local/cover.png',
        icon: LucideIcons.graduationCap,
      ),
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(LucideIcons.graduationCap), findsOneWidget);
    expect(
      tester.getSize(find.byType(CoverThumb)),
      Size.square(AppIconSquareSize.dense.dimension),
    );
  });

  testWidgets('a heading shows the picture, never an icon instead of it', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const CoverHeading(
        imageUrl: null,
        icon: LucideIcons.layers,
        child: Text('Медицина'),
      ),
    );
    expect(find.text('Медицина'), findsOneWidget);
    expect(find.byType(CoverThumb), findsNothing);
  });
}
