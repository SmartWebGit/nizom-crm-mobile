import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/otp_code_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

void main() {
  group('AppTextField', () {
    Future<double> fieldHeight(
      WidgetTester tester, {
      int? minLines,
      int? maxLines = 1,
      String text = '',
    }) async {
      final controller = TextEditingController(text: text);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              label: 'Comment',
              minLines: minLines,
              maxLines: maxLines,
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(TextField)).height;
    }

    testWidgets('is one line by default', (tester) async {
      final empty = await fieldHeight(tester);
      final withNewlines = await fieldHeight(tester, text: 'a\nb\nc');
      expect(withNewlines, empty);
    });

    testWidgets('minLines makes the empty field taller', (tester) async {
      final oneLine = await fieldHeight(tester);
      final threeLines = await fieldHeight(tester, minLines: 3, maxLines: 5);
      expect(threeLines, greaterThan(oneLine));
    });

    testWidgets('a multiline field grows with its text up to maxLines', (
      tester,
    ) async {
      final two = await fieldHeight(
        tester,
        minLines: 1,
        maxLines: 4,
        text: 'a\nb',
      );
      final four = await fieldHeight(
        tester,
        minLines: 1,
        maxLines: 4,
        text: 'a\nb\nc\nd',
      );
      final ten = await fieldHeight(
        tester,
        minLines: 1,
        maxLines: 4,
        text: List.filled(10, 'x').join('\n'),
      );
      expect(four, greaterThan(two));
      expect(ten, four, reason: 'beyond maxLines the field scrolls inside');
    });

    testWidgets('a hidden field cannot be multiline', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      expect(
        () => AppTextField(
          controller: controller,
          label: 'Password',
          obscure: true,
          maxLines: 2,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('animates obscure toggle between visible and hidden', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'secret');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              label: 'Password',
              obscure: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility_outlined), findsNothing);
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('shake() triggers shake animation without throwing', (
      tester,
    ) async {
      final controller = TextEditingController();
      final fieldKey = GlobalKey<AppTextFieldState>();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppTextField(
              key: fieldKey,
              controller: controller,
              label: 'Username',
              prefixIcon: Icons.person_outline,
            ),
          ),
        ),
      );

      expect(fieldKey.currentState, isNotNull);
      fieldKey.currentState!.shake();

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('hasError paints the frame in the error color, no message', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      Future<Color> frameColor({required bool hasError}) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: AppTextField(
                controller: controller,
                label: 'Username',
                hasError: hasError,
              ),
            ),
          ),
        );
        final decoration = tester
            .widget<InputDecorator>(find.byType(InputDecorator))
            .decoration;
        return (decoration.enabledBorder! as OutlineInputBorder)
            .borderSide
            .color;
      }

      final error = AppColors.light.fieldErrorBorder;
      expect(await frameColor(hasError: true), error);
      expect(await frameColor(hasError: false), isNot(error));
    });

    testWidgets('focuses smoothly and animates prefix icon', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              focusNode: focusNode,
              label: 'Username',
              prefixIcon: Icons.person_outline,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
    });
  });

  group('OtpCodeField', () {
    testWidgets('shake() triggers shake animation without throwing', (
      tester,
    ) async {
      final controller = TextEditingController();
      final fieldKey = GlobalKey<OtpCodeFieldState>();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: OtpCodeField(
              key: fieldKey,
              controller: controller,
              label: 'Code',
              hint: '000000',
              validator: (v) => null,
            ),
          ),
        ),
      );

      expect(fieldKey.currentState, isNotNull);
      fieldKey.currentState!.shake();

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
