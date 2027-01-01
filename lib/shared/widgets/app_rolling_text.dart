import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_slide_switcher.dart';

/// A figure of a total ("1 500 TJS", "12", "85 %") that rolls like a counter when it changes: a
/// bigger number comes up from below, a smaller one drops from above. The first value and an equal
/// one just stand. "Remove animations" in the system swaps at once.
///
/// For the numbers of a report or a KPI tile that change with the period or after a refresh; a
/// row of a list does not need it.
class AppRollingText extends StatelessWidget {
  const AppRollingText(
    this.text, {
    super.key,
    this.style,
    this.alignment = Alignment.centerLeft,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;

  /// Where a shorter figure sits while the old and the new one overlap.
  final AlignmentGeometry alignment;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return AppSlideSwitcher<RollingFigure>(
      value: RollingFigure(text),
      axis: Axis.vertical,
      shift: 0.6,
      clip: true,
      alignment: alignment,
      child: Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}

/// The text of [AppRollingText] ordered by the number in it, so the roll knows its way. Equal only
/// to the same text.
@immutable
class RollingFigure implements Comparable<RollingFigure> {
  RollingFigure(this.text) : number = _numberIn(text);

  final String text;

  /// The number written in [text] (spaces between thousands, a comma or a dot, a minus); 0 if none.
  final double number;

  static final _junk = RegExp(r'[^0-9,.\-−]');

  static double _numberIn(String text) {
    final cleaned = text
        .replaceAll(_junk, '')
        .replaceAll('−', '-')
        .replaceAll(',', '.');
    // A minus counts only before the figure ("−300"), not between digits ("2026-12").
    final match =
        RegExp(r'^-?\d+(\.\d+)?').firstMatch(cleaned) ??
        RegExp(r'\d+(\.\d+)?').firstMatch(cleaned);
    return match == null ? 0 : double.parse(match.group(0)!);
  }

  @override
  int compareTo(RollingFigure other) {
    final byNumber = number.compareTo(other.number);
    return byNumber != 0 ? byNumber : text.compareTo(other.text);
  }

  @override
  bool operator ==(Object other) =>
      other is RollingFigure && other.text == text;

  @override
  int get hashCode => text.hashCode;
}
