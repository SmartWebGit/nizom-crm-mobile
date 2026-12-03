import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// The exam score of the student sheet (DESIGN.md, "Шторка «Ученик на уроке»"): the score big over
/// "/ 100", quick buttons 100…60 and a keypad with "clear" and "erase". No system keyboard, so the
/// sheet stays still while the mentor goes from student to student.
class JournalScorePad extends StatelessWidget {
  const JournalScorePad({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  /// `null` or `0`: no score.
  final double? value;
  final int max;

  /// `0` takes the score away. `null`: the pad is off (the student is absent or not marked).
  final ValueChanged<double>? onChanged;

  static const List<int> _quick = [100, 90, 80, 70, 60];

  String get _text => formatScoreField(value);

  void _digit(BuildContext context, String digit) {
    // A fraction typed on the web is replaced, not continued.
    final before = _text.contains('.') || _text.contains(',') ? '' : _text;
    final next = double.parse('$before$digit');
    if (next > max) {
      ScaffoldMessenger.of(context)
          .showWarning(context.l10n.journalGradeOutOfRange(max));
      return;
    }
    onChanged!(next);
  }

  void _erase() {
    final text = _text;
    final shorter = text.length > 1 ? text.substring(0, text.length - 1) : '';
    onChanged!(double.tryParse(shorter.replaceAll(',', '.')) ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final enabled = onChanged != null;

    Widget row(List<Widget> children) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s1h),
      child: Row(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const SizedBox(width: AppSpacing.s1h),
            Expanded(child: child),
          ],
        ],
      ),
    );

    Widget key(
      String label,
      VoidCallback press, {
      String? semantics,
      IconData? icon,
    }) {
      final button = AppButton(
        label: label,
        icon: icon,
        size: AppButtonSize.medium,
        variant: AppButtonVariant.secondary,
        onPressed: enabled ? press : null,
      );
      return semantics == null
          ? button
          : Semantics(label: semantics, child: button);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.secondaryFill,
            borderRadius: AppRadius.mdBorder,
            border: Border.all(color: colors.border, width: AppSizes.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _text.isEmpty ? '—' : _text,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: _text.isEmpty
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                ),
                const SizedBox(width: AppSpacing.s1),
                Text(
                  '/ $max',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        row([
          for (final score in _quick)
            AppButton(
              label: '$score',
              size: AppButtonSize.small,
              variant: AppButtonVariant.outline,
              onPressed: enabled ? () => onChanged!(score.toDouble()) : null,
            ),
        ]),
        for (final line in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          row([
            for (final digit in line) key(digit, () => _digit(context, digit)),
          ]),
        row([
          key('C', () => onChanged!(0), semantics: l10n.journalScoreClear),
          key('0', () => _digit(context, '0')),
          key(
            '',
            _erase,
            semantics: l10n.journalScoreErase,
            icon: LucideIcons.delete,
          ),
        ]),
      ],
    );
  }
}
