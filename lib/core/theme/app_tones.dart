import 'package:material_ui/material_ui.dart';

/// Accent color of one subject: [color] for dots, tiles and the lesson-card stripe, [text] for
/// initials and captions drawn on a [color] tint (contrast-checked, AA).
@immutable
class SubjectColor {
  const SubjectColor({required this.color, required this.text});

  final Color color;
  final Color text;

  static SubjectColor lerp(SubjectColor a, SubjectColor b, double t) {
    return SubjectColor(
      color: Color.lerp(a.color, b.color, t)!,
      text: Color.lerp(a.text, b.text, t)!,
    );
  }
}

/// A soft plate and the text drawn on it: badges and initials avatars (AA 4.5:1, checked by
/// `test/core/theme/app_colors_contrast_test.dart`).
@immutable
class ToneColors {
  const ToneColors(this.background, this.foreground);

  final Color background;
  final Color foreground;

  static ToneColors lerp(ToneColors a, ToneColors b, double t) => ToneColors(
    Color.lerp(a.background, b.background, t)!,
    Color.lerp(a.foreground, b.foreground, t)!,
  );
}

/// Meaning of a badge or a soft plate. The text of a status comes from the enum extension, the
/// tone only picks the colors.
enum AppTone { success, info, warning, error, neutral }

/// The four looks of a row card (`AppTile`), DESIGN.md "Состояния строки-карточки".
enum TileState {
  /// Everything else.
  normal,

  /// The current lesson, the chosen student, an unread notification.
  selected,

  /// Something to do: the topic is empty, the lesson is not marked.
  attention,

  /// Something went wrong: absent, a debt, an invalid value.
  problem,
}

/// Face, border and bottom edge of a [TileState]. [text] is set only where the row's title changes
/// color (the problem row is red).
@immutable
class TileColors {
  const TileColors({
    required this.fill,
    required this.border,
    required this.edge,
    this.text,
  });

  final Color fill;
  final Color border;
  final Color edge;
  final Color? text;
}
