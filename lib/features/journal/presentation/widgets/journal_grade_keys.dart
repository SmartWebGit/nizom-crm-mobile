import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// The grade of a regular lesson as a grid of keys 0..[max] (DESIGN.md, "Шторка «Ученик на
/// уроке»"): one tap puts the grade, the picked key is blue, a tap on it takes the grade away
/// (`0`). A fractional grade from the web picks no key; tapping one replaces it.
class JournalGradeKeys extends StatelessWidget {
  const JournalGradeKeys({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final double? value;
  final int max;

  /// `null`: the keys are off (the student is absent or not marked).
  final ValueChanged<int>? onChanged;

  static const int _columns = 6;

  @override
  Widget build(BuildContext context) {
    final picked = value;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpacing.s2;
        final width = (constraints.maxWidth - gap * (_columns - 1)) / _columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var grade = 0; grade <= max; grade++)
              SizedBox(
                width: width,
                child: AppButton(
                  label: '$grade',
                  size: AppButtonSize.medium,
                  variant: picked == grade
                      ? AppButtonVariant.primary
                      : AppButtonVariant.secondary,
                  onPressed: onChanged == null
                      ? null
                      : () => onChanged!(picked == grade ? 0 : grade),
                ),
              ),
          ],
        );
      },
    );
  }
}
