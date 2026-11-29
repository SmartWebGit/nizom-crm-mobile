import 'package:flutter/widgets.dart';

/// Spacing in steps of 2 (DESIGN.md, "Отступы"). The `h` names are the half steps between the
/// 4 dp grid values: [s1h] 6, [s2h] 10, [s4h] 20.
abstract final class AppSpacing {
  static const double s1 = 4;
  static const double s1h = 6;
  static const double s2 = 8;
  static const double s2h = 10;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s4h = 20;
  static const double s5 = 24;
  static const double s6 = 32;

  /// Left/right padding of every screen (12 in the tactile kit).
  static const double screenH = 12;
}

/// Corner radii (DESIGN.md): badges and the segment thumb [sm], avatars [avatar], journal keys and
/// the stepper [key], rows, fields and the medium button [md], the big button and cards [lg],
/// dialogs [xl], bottom sheets [sheet] (top corners only).
abstract final class AppRadius {
  static const double sm = 8;
  static const double avatar = 10;
  static const double key = 11;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double sheet = 24;

  static const BorderRadius smBorder = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius avatarBorder = BorderRadius.all(
    Radius.circular(avatar),
  );
  static const BorderRadius keyBorder = BorderRadius.all(Radius.circular(key));
  static const BorderRadius mdBorder = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBorder = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlBorder = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius sheetBorder = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

/// Fixed heights, touch targets, borders and edges (DESIGN.md, "Размеры").
abstract final class AppSizes {
  /// Minimum touch target. Smaller controls (a 32 button, the 34 close button) get an invisible
  /// tap area up to this size.
  static const double minTouch = 44;

  /// Buttons: main action of a screen / an ordinary one / a small one inside a row.
  static const double buttonLarge = 54;
  static const double buttonMedium = 46;
  static const double buttonSmall = 32;

  /// Square icon buttons: primary / outline (back, "more") / secondary (close).
  static const double iconButton = 44;
  static const double iconButtonMedium = 40;
  static const double iconButtonSmall = 34;

  /// Text field height.
  static const double field = 46;

  /// Filter chip height (the tap area is extended to [minTouch]).
  static const double chip = 36;

  /// Row card without a second line / with one.
  static const double row = 48;
  static const double rowTall = 64;

  /// A journal status key.
  static const double statusKey = 44;

  /// A stepper button and the segmented control.
  static const double stepper = 38;
  static const double segmented = 38;

  /// Initials avatar in a row / in a screen header.
  static const double avatar = 34;
  static const double avatarLarge = 56;

  /// The photo on the profile card.
  static const double avatarHero = 72;

  /// The start time on the left of a lesson row (`LessonRow`): room for `14:00` in 14/800.
  static const double lessonTime = 48;

  /// Icon squares (`AppIconSquare`): a counter plate on "Today" / a journal row / an ordinary row
  /// and a stat plate / a notification / a card that leads with its icon.
  static const double iconSquareSmall = 26;
  static const double iconSquareDense = 32;
  static const double iconSquare = 34;
  static const double iconSquareLarge = 40;
  static const double iconSquareCard = 52;

  /// Border of cards, rows and fields.
  static const double border = 1.5;

  /// The darker strip under a button (the "edge") and under a row or key.
  static const double edge = 3;
  static const double edgeTile = 2;
}
