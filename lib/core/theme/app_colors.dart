import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/theme/dark_palette.dart';
import 'package:nizom_crm_mobile/core/theme/light_palette.dart';

// Everyone who reads `AppColors` also reads its tones: one import for both.
export 'package:nizom_crm_mobile/core/theme/app_tones.dart';

/// Colors the Material [ColorScheme] has no slot for: faces and edges of the tactile buttons, soft
/// badge plates, row states, avatar pairs, subjects. Values: DESIGN.md, "Цвета". Read them with
/// `context.appColors`.
///
/// Why a face and an edge: every pressable thing has a darker strip under it (the "edge"), and a
/// press moves the face down onto it.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.card,
    required this.border,
    required this.success,
    required this.onSuccess,
    required this.successFill,
    required this.successEdge,
    required this.warning,
    required this.onWarning,
    required this.warningFill,
    required this.warningEdge,
    required this.errorFill,
    required this.errorEdge,
    required this.dangerBorder,
    required this.neutral,
    required this.neutralEdge,
    required this.primaryFill,
    required this.primaryEdge,
    required this.primaryText,
    required this.primarySoft,
    required this.selectedBorder,
    required this.secondaryFill,
    required this.secondaryEdge,
    required this.disabledFill,
    required this.disabledEdge,
    required this.onDisabled,
    required this.track,
    required this.thumb,
    required this.thumbEdge,
    required this.muted,
    required this.skeleton,
    required this.inputBorder,
    required this.field,
    required this.fieldErrorFill,
    required this.fieldErrorBorder,
    required this.attentionFill,
    required this.attentionBorder,
    required this.attentionEdge,
    required this.problemFill,
    required this.problemBorder,
    required this.successText,
    required this.warningText,
    required this.errorText,
    required this.infoText,
    required this.neutralText,
    required this.successSoft,
    required this.infoSoft,
    required this.warningSoft,
    required this.errorSoft,
    required this.neutralSoft,
    required this.female,
    required this.femaleText,
    required this.tint,
    required this.shadow,
    required this.snackSuccess,
    required this.snackError,
    required this.snackWarning,
    required this.snackInfo,
    required this.avatars,
    required this.subjects,
  });

  /// Card face and its 1.5 px border (= `surfaceContainer` and `outlineVariant`), kept here so a
  /// widget that draws a tile needs one object.
  final Color card;
  final Color border;

  /// Status green for icons, dots and bars. Buttons use [successFill] (white text passes AA).
  final Color success;

  /// Text and icons on [successFill], [primaryFill], [errorFill] and [neutral]: white.
  final Color onSuccess;
  final Color successFill;
  final Color successEdge;

  /// Status amber for icons, dots and bars on the card (3:1).
  final Color warning;

  /// Text and icons on [warningFill]: dark, because white on amber is 2.15:1.
  final Color onWarning;
  final Color warningFill;
  final Color warningEdge;

  /// Danger button and the "absent" key. `ColorScheme.error` stays for icons and borders.
  final Color errorFill;
  final Color errorEdge;

  /// Border and edge of the white "danger outline" button ("Выйти", "Отменить урок").
  final Color dangerBorder;

  /// "Excused": slate face with white icon, and its edge.
  final Color neutral;
  final Color neutralEdge;

  /// Main button, active nav item, the current lesson card (white text on top).
  final Color primaryFill;
  final Color primaryEdge;

  /// Accent for text and icons on the screen and on cards (links, outline button label).
  final Color primaryText;

  /// "Selected / now": active nav plate, selected row, info badge.
  final Color primarySoft;

  /// Border and edge of a selected row.
  final Color selectedBorder;

  /// Secondary button and an unselected journal key.
  final Color secondaryFill;
  final Color secondaryEdge;

  /// A button that cannot be pressed right now (with a lock when the subscription is paused).
  final Color disabledFill;
  final Color disabledEdge;
  final Color onDisabled;

  /// Track of a segmented control, inactive folder tab, inactive nav tile.
  final Color track;

  /// Selected thumb of a segmented control and its edge.
  final Color thumb;
  final Color thumbEdge;

  /// Quiet background inside a card (small plates, chips).
  final Color muted;

  /// Skeleton loading blocks (visible on both the screen and the card).
  final Color skeleton;

  /// Border of text fields (1.5 px).
  final Color inputBorder;

  /// Face of a text field.
  final Color field;

  /// Text field with an error.
  final Color fieldErrorFill;
  final Color fieldErrorBorder;

  /// "Needs attention" row.
  final Color attentionFill;
  final Color attentionBorder;
  final Color attentionEdge;

  /// "Problem" row (absent, debt). Its title uses [errorText].
  final Color problemFill;
  final Color problemBorder;

  /// Text of each tone on its soft plate and on the card.
  final Color successText;
  final Color warningText;
  final Color errorText;
  final Color infoText;
  final Color neutralText;

  /// Soft plates of badges.
  final Color successSoft;
  final Color infoSoft;
  final Color warningSoft;
  final Color errorSoft;
  final Color neutralSoft;

  /// Pink badge tokens reserved solely for the Female `GenderBadge`.
  final Color female;
  final Color femaleText;

  /// Opacity of a status color used as a light background (0.10 light, 0.15 dark).
  final double tint;

  /// Soft shadow of popovers, menus, toasts and dialogs (cards use an edge instead).
  final Color shadow;

  /// Status icons of a toast, drawn on `ColorScheme.inverseSurface` (dark in both themes).
  final Color snackSuccess;
  final Color snackError;
  final Color snackWarning;
  final Color snackInfo;

  /// Five initials-avatar pairs; a person always gets the same one ([avatar]).
  final List<ToneColors> avatars;

  /// Four subject colors, in the order of DESIGN.md: 0 blue, 1 violet, 2 teal, 3 slate (other).
  final List<SubjectColor> subjects;

  /// Subject color by slot. Which subject gets which slot is decided once, by `subjectId`, in the
  /// feature code, never by the subject name.
  SubjectColor subject(int slot) => subjects[slot % subjects.length];

  /// Avatar colors of a person: picked by their id, so they never change between screens.
  ToneColors avatar(int id) => avatars[id.abs() % avatars.length];

  /// The violet pair of everything about an exam: the "ЭКЗ · 0–100" badge, the exam column of the
  /// month table.
  ToneColors get exam => avatars[1];

  /// A status color as a light background.
  Color tinted(Color color) => color.withValues(alpha: tint);

  /// A small plate on a filled hero [face] (the icon square, a badge): the face a shade darker.
  /// White text keeps AA on it; a translucent white plate would make the face lighter and drop the
  /// contrast below 4.5. Text on a hero face is always the full `onSuccess`, never translucent.
  Color heroPlate(Color face) =>
      Color.alphaBlend(Colors.black.withValues(alpha: 0.18), face);

  /// A wide inset block on a filled hero [face], quieter than [heroPlate].
  Color heroInset(Color face) =>
      Color.alphaBlend(Colors.black.withValues(alpha: 0.10), face);

  /// Soft plate and text of a badge tone.
  ToneColors soft(AppTone tone) => switch (tone) {
    AppTone.success => ToneColors(successSoft, successText),
    AppTone.info => ToneColors(infoSoft, infoText),
    AppTone.warning => ToneColors(warningSoft, warningText),
    AppTone.error => ToneColors(errorSoft, errorText),
    AppTone.neutral => ToneColors(neutralSoft, neutralText),
  };

  /// The full colour of a tone for the marks of a chart: a bar, a column, a legend's square. Text
  /// next to them stays in the text colours.
  Color fill(AppTone tone) => switch (tone) {
    AppTone.success => successFill,
    AppTone.info => primaryFill,
    AppTone.warning => warningFill,
    AppTone.error => errorFill,
    AppTone.neutral => neutral,
  };

  /// Face, border and edge of a row card in [state].
  TileColors tile(TileState state) => switch (state) {
    TileState.normal => TileColors(fill: card, border: border, edge: border),
    TileState.selected => TileColors(
      fill: primarySoft,
      border: selectedBorder,
      edge: selectedBorder,
    ),
    TileState.attention => TileColors(
      fill: attentionFill,
      border: attentionBorder,
      edge: attentionEdge,
    ),
    TileState.problem => TileColors(
      fill: problemFill,
      border: problemBorder,
      edge: problemBorder,
      text: errorText,
    ),
  };

  static const AppColors light = lightPalette;

  static const AppColors dark = darkPalette;

  @override
  AppColors copyWith({List<SubjectColor>? subjects}) {
    // Themes are built from the two constants above; only the subject list is ever swapped (tests).
    return AppColors(
      card: card,
      border: border,
      success: success,
      onSuccess: onSuccess,
      successFill: successFill,
      successEdge: successEdge,
      warning: warning,
      onWarning: onWarning,
      warningFill: warningFill,
      warningEdge: warningEdge,
      errorFill: errorFill,
      errorEdge: errorEdge,
      dangerBorder: dangerBorder,
      neutral: neutral,
      neutralEdge: neutralEdge,
      primaryFill: primaryFill,
      primaryEdge: primaryEdge,
      primaryText: primaryText,
      primarySoft: primarySoft,
      selectedBorder: selectedBorder,
      secondaryFill: secondaryFill,
      secondaryEdge: secondaryEdge,
      disabledFill: disabledFill,
      disabledEdge: disabledEdge,
      onDisabled: onDisabled,
      track: track,
      thumb: thumb,
      thumbEdge: thumbEdge,
      muted: muted,
      skeleton: skeleton,
      inputBorder: inputBorder,
      field: field,
      fieldErrorFill: fieldErrorFill,
      fieldErrorBorder: fieldErrorBorder,
      attentionFill: attentionFill,
      attentionBorder: attentionBorder,
      attentionEdge: attentionEdge,
      problemFill: problemFill,
      problemBorder: problemBorder,
      successText: successText,
      warningText: warningText,
      errorText: errorText,
      infoText: infoText,
      neutralText: neutralText,
      successSoft: successSoft,
      infoSoft: infoSoft,
      warningSoft: warningSoft,
      errorSoft: errorSoft,
      neutralSoft: neutralSoft,
      female: female,
      femaleText: femaleText,
      tint: tint,
      shadow: shadow,
      snackSuccess: snackSuccess,
      snackError: snackError,
      snackWarning: snackWarning,
      snackInfo: snackInfo,
      avatars: avatars,
      subjects: subjects ?? this.subjects,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      card: c(card, other.card),
      border: c(border, other.border),
      success: c(success, other.success),
      onSuccess: c(onSuccess, other.onSuccess),
      successFill: c(successFill, other.successFill),
      successEdge: c(successEdge, other.successEdge),
      warning: c(warning, other.warning),
      onWarning: c(onWarning, other.onWarning),
      warningFill: c(warningFill, other.warningFill),
      warningEdge: c(warningEdge, other.warningEdge),
      errorFill: c(errorFill, other.errorFill),
      errorEdge: c(errorEdge, other.errorEdge),
      dangerBorder: c(dangerBorder, other.dangerBorder),
      neutral: c(neutral, other.neutral),
      neutralEdge: c(neutralEdge, other.neutralEdge),
      primaryFill: c(primaryFill, other.primaryFill),
      primaryEdge: c(primaryEdge, other.primaryEdge),
      primaryText: c(primaryText, other.primaryText),
      primarySoft: c(primarySoft, other.primarySoft),
      selectedBorder: c(selectedBorder, other.selectedBorder),
      secondaryFill: c(secondaryFill, other.secondaryFill),
      secondaryEdge: c(secondaryEdge, other.secondaryEdge),
      disabledFill: c(disabledFill, other.disabledFill),
      disabledEdge: c(disabledEdge, other.disabledEdge),
      onDisabled: c(onDisabled, other.onDisabled),
      track: c(track, other.track),
      thumb: c(thumb, other.thumb),
      thumbEdge: c(thumbEdge, other.thumbEdge),
      muted: c(muted, other.muted),
      skeleton: c(skeleton, other.skeleton),
      inputBorder: c(inputBorder, other.inputBorder),
      field: c(field, other.field),
      fieldErrorFill: c(fieldErrorFill, other.fieldErrorFill),
      fieldErrorBorder: c(fieldErrorBorder, other.fieldErrorBorder),
      attentionFill: c(attentionFill, other.attentionFill),
      attentionBorder: c(attentionBorder, other.attentionBorder),
      attentionEdge: c(attentionEdge, other.attentionEdge),
      problemFill: c(problemFill, other.problemFill),
      problemBorder: c(problemBorder, other.problemBorder),
      successText: c(successText, other.successText),
      warningText: c(warningText, other.warningText),
      errorText: c(errorText, other.errorText),
      infoText: c(infoText, other.infoText),
      neutralText: c(neutralText, other.neutralText),
      successSoft: c(successSoft, other.successSoft),
      infoSoft: c(infoSoft, other.infoSoft),
      warningSoft: c(warningSoft, other.warningSoft),
      errorSoft: c(errorSoft, other.errorSoft),
      neutralSoft: c(neutralSoft, other.neutralSoft),
      female: c(female, other.female),
      femaleText: c(femaleText, other.femaleText),
      tint: lerpDouble(tint, other.tint, t)!,
      shadow: c(shadow, other.shadow),
      snackSuccess: c(snackSuccess, other.snackSuccess),
      snackError: c(snackError, other.snackError),
      snackWarning: c(snackWarning, other.snackWarning),
      snackInfo: c(snackInfo, other.snackInfo),
      avatars: [
        for (var i = 0; i < avatars.length; i++)
          ToneColors.lerp(avatars[i], other.avatars[i], t),
      ],
      subjects: [
        for (var i = 0; i < subjects.length; i++)
          SubjectColor.lerp(subjects[i], other.subjects[i], t),
      ],
    );
  }
}

/// `context.appColors` instead of `Theme.of(context).extension<AppColors>()!`.
extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
