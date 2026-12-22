import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// "−  [8]  +" on a journal row in the grades mode (DESIGN.md, "Журнал · день"): a grey minus key,
/// the grade as a field to type into, a soft-blue plus key. `0` and `null` are the same "no grade"
/// (the server reads them so), shown as a dash.
///
/// A number above [max] is not accepted: [onRejected] says so, and the field keeps what it had.
class GradeStepper extends StatefulWidget {
  const GradeStepper({
    super.key,
    required this.value,
    required this.max,
    required this.step,
    required this.onChanged,
    required this.onRejected,
    required this.semanticLabel,
    required this.decreaseLabel,
    required this.increaseLabel,
  });

  final double? value;
  final int max;

  /// What one press of `−` or `+` adds: 1 on the 0–10 scale, 5 on the 0–100 one.
  final int step;

  /// `0` means the grade was taken away.
  final ValueChanged<double> onChanged;

  /// The person typed a number above [max].
  final VoidCallback onRejected;
  final String semanticLabel;
  final String decreaseLabel;
  final String increaseLabel;

  static const double keyWidth = 40;
  static const double fieldWidth = 58;
  static const double height = AppSizes.statusKey;

  @override
  State<GradeStepper> createState() => _GradeStepperState();
}

class _GradeStepperState extends State<GradeStepper> {
  late final TextEditingController _text = TextEditingController(
    text: formatScoreField(widget.value),
  );
  final FocusNode _focus = FocusNode();

  static double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  @override
  void didUpdateWidget(GradeStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The value changed from outside (a key, the other mode, a reload): show it. While the person
    // types, "7." or an empty field must stay as typed.
    final typed = _parse(_text.text) ?? 0;
    if (typed != (widget.value ?? 0)) {
      _text.text = formatScoreField(widget.value);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _type(String text) {
    if (text.trim().isEmpty) {
      widget.onChanged(0);
      return;
    }
    final number = _parse(text);
    if (number != null) widget.onChanged(number);
  }

  void _move(int delta) {
    _focus.unfocus();
    final next = ((widget.value ?? 0) + delta).clamp(0, widget.max).toDouble();
    _text.text = formatScoreField(next);
    final moved = next != (widget.value ?? 0);
    widget.onChanged(next);
    // At 0 or the maximum the value stays: no step to hear.
    if (moved) AppSounds.play(delta > 0 ? AppSound.up : AppSound.down);
  }

  /// Digits and one separator, never above the top of the scale.
  TextEditingValue _filter(TextEditingValue before, TextEditingValue after) {
    final text = after.text;
    if (text.isEmpty) return after;
    if (!RegExp(r'^\d{1,3}([.,]\d?)?$').hasMatch(text)) return before;
    if ((_parse(text) ?? 0) > widget.max) {
      widget.onRejected();
      return before;
    }
    return after;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final value = widget.value ?? 0;

    Widget key({
      required IconData icon,
      required String label,
      required Color face,
      required Color edge,
      required Color foreground,
      required bool enabled,
      required int delta,
    }) {
      return EdgePressable(
        onTap: enabled ? () => _move(delta) : null,
        face: enabled ? face : colors.secondaryFill,
        edge: enabled ? edge : colors.secondaryEdge,
        borderRadius: AppRadius.keyBorder,
        semanticLabel: label,
        repeatOnHold: true,
        child: SizedBox(
          width: GradeStepper.keyWidth,
          height: GradeStepper.height - AppSizes.edgeTile,
          child: Icon(
            icon,
            size: 20,
            color: enabled ? foreground : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final border = OutlineInputBorder(
      borderRadius: AppRadius.keyBorder,
      borderSide: BorderSide(color: colors.border, width: AppSizes.border),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        key(
          icon: LucideIcons.minus,
          label: widget.decreaseLabel,
          face: colors.secondaryFill,
          edge: colors.secondaryEdge,
          foreground: theme.colorScheme.onSurface,
          enabled: value > 0,
          delta: -widget.step,
        ),
        const SizedBox(width: AppSpacing.s1),
        SizedBox(
          width: GradeStepper.fieldWidth,
          height: GradeStepper.height,
          child: Semantics(
            label: widget.semanticLabel,
            child: TextField(
              controller: _text,
              focusNode: _focus,
              textAlign: TextAlign.center,
              textAlignVertical: TextAlignVertical.center,
              expands: true,
              maxLines: null,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [TextInputFormatter.withFunction(_filter)],
              style: theme.textTheme.titleMedium,
              onChanged: _type,
              onTapOutside: (_) => _focus.unfocus(),
              decoration: InputDecoration(
                hintText: '—',
                isDense: true,
                contentPadding: EdgeInsets.zero,
                filled: true,
                fillColor: colors.card,
                border: border,
                enabledBorder: border,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s1),
        key(
          icon: LucideIcons.plus,
          label: widget.increaseLabel,
          face: colors.primarySoft,
          edge: colors.selectedBorder,
          foreground: colors.primaryText,
          enabled: value < widget.max,
          delta: widget.step,
        ),
      ],
    );
  }
}
