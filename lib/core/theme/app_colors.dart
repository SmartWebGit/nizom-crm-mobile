import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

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

  /// Soft plate and text of a badge tone.
  ToneColors soft(AppTone tone) => switch (tone) {
    AppTone.success => ToneColors(successSoft, successText),
    AppTone.info => ToneColors(infoSoft, infoText),
    AppTone.warning => ToneColors(warningSoft, warningText),
    AppTone.error => ToneColors(errorSoft, errorText),
    AppTone.neutral => ToneColors(neutralSoft, neutralText),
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

  static const AppColors light = AppColors(
    card: Color(0xFFFFFFFF),
    border: Color(0xFFE1E7F0),
    success: Color(0xFF16A34A),
    onSuccess: Color(0xFFFFFFFF),
    // The canvas has #16A34A: white text on it is 3.3:1, AA needs 4.5.
    successFill: Color(0xFF15803D),
    successEdge: Color(0xFF0F6A32),
    warning: Color(0xFFD97706),
    onWarning: Color(0xFF0F172A),
    warningFill: Color(0xFFF59E0B),
    warningEdge: Color(0xFFC27803),
    errorFill: Color(0xFFDC2626),
    errorEdge: Color(0xFFA51B1B),
    dangerBorder: Color(0xFFF5B5B5),
    neutral: Color(0xFF64748B),
    neutralEdge: Color(0xFF475569),
    primaryFill: Color(0xFF2563EB),
    primaryEdge: Color(0xFF1E4BB8),
    primaryText: Color(0xFF1E4BB8),
    primarySoft: Color(0xFFEAF1FF),
    selectedBorder: Color(0xFF9DB8F2),
    secondaryFill: Color(0xFFF2F5FA),
    secondaryEdge: Color(0xFFDCE3EE),
    disabledFill: Color(0xFFCBD5E1),
    disabledEdge: Color(0xFFB6C2D4),
    onDisabled: Color(0xFF5B6B82),
    track: Color(0xFFE8ECF2),
    thumb: Color(0xFFFFFFFF),
    thumbEdge: Color(0xFFD3DAE5),
    muted: Color(0xFFF2F5FA),
    skeleton: Color(0xFFBCC8D8),
    inputBorder: Color(0xFFE1E7F0),
    field: Color(0xFFFFFFFF),
    fieldErrorFill: Color(0xFFFFF7F7),
    fieldErrorBorder: Color(0xFFF5A3A3),
    attentionFill: Color(0xFFFFFBEB),
    attentionBorder: Color(0xFFF5C542),
    attentionEdge: Color(0xFFE3AE1C),
    problemFill: Color(0xFFFFF7F7),
    problemBorder: Color(0xFFF5C2C2),
    successText: Color(0xFF166534),
    warningText: Color(0xFF92400E),
    errorText: Color(0xFFB91C1C),
    infoText: Color(0xFF1E4BB8),
    neutralText: Color(0xFF5B6B82),
    successSoft: Color(0xFFDCFCE7),
    infoSoft: Color(0xFFEAF1FF),
    warningSoft: Color(0xFFFEF3C7),
    errorSoft: Color(0xFFFEE2E2),
    neutralSoft: Color(0xFFF2F5FA),
    female: Color(0xFFDB2777),
    femaleText: Color(0xFFBE185D),
    tint: 0.10,
    shadow: Color(0x470F172A),
    snackSuccess: Color(0xFF4ADE80),
    snackError: Color(0xFFF87171),
    snackWarning: Color(0xFFFBBF24),
    snackInfo: Color(0xFF93C5FD),
    avatars: [
      ToneColors(Color(0xFFDBE7FF), Color(0xFF1E4BB8)),
      ToneColors(Color(0xFFEDE4FF), Color(0xFF5B2EC2)),
      ToneColors(Color(0xFFDCFCE7), Color(0xFF166534)),
      ToneColors(Color(0xFFFEF3C7), Color(0xFF92400E)),
      ToneColors(Color(0xFFFEE2E2), Color(0xFFA51B1B)),
    ],
    subjects: [
      SubjectColor(color: Color(0xFF4169E1), text: Color(0xFF2859B1)),
      SubjectColor(color: Color(0xFF8B5CF6), text: Color(0xFF6D28D9)),
      SubjectColor(color: Color(0xFF0891B2), text: Color(0xFF0C6A84)),
      SubjectColor(color: Color(0xFF64748B), text: Color(0xFF475569)),
    ],
  );

  static const AppColors dark = AppColors(
    card: Color(0xFF1A2438),
    border: Color(0xFF2A3650),
    success: Color(0xFF22C55E),
    onSuccess: Color(0xFFFFFFFF),
    successFill: Color(0xFF15803D),
    successEdge: Color(0xFF0F6A32),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF0F172A),
    warningFill: Color(0xFFF59E0B),
    warningEdge: Color(0xFFC27803),
    errorFill: Color(0xFFDC2626),
    errorEdge: Color(0xFFA51B1B),
    dangerBorder: Color(0xFF7A3440),
    neutral: Color(0xFF64748B),
    neutralEdge: Color(0xFF475569),
    primaryFill: Color(0xFF2563EB),
    primaryEdge: Color(0xFF1E4BB8),
    primaryText: Color(0xFF60A5FA),
    primarySoft: Color(0xFF1E2F55),
    selectedBorder: Color(0xFF3B5A9A),
    secondaryFill: Color(0xFF24304A),
    secondaryEdge: Color(0xFF0A1120),
    disabledFill: Color(0xFF334155),
    disabledEdge: Color(0xFF1E293B),
    onDisabled: Color(0xFF94A3B8),
    track: Color(0xFF141E31),
    thumb: Color(0xFF2A3650),
    thumbEdge: Color(0xFF0A1120),
    muted: Color(0xFF24304A),
    skeleton: Color(0xFF475569),
    inputBorder: Color(0xFF2A3650),
    field: Color(0xFF141E31),
    fieldErrorFill: Color(0xFF2A1A22),
    fieldErrorBorder: Color(0xFF7A3440),
    attentionFill: Color(0xFF2E2610),
    attentionBorder: Color(0xFF6B5414),
    attentionEdge: Color(0xFF6B5414),
    problemFill: Color(0xFF2A1A22),
    problemBorder: Color(0xFF5A2A33),
    successText: Color(0xFF86EFAC),
    warningText: Color(0xFFFCD34D),
    errorText: Color(0xFFF87171),
    infoText: Color(0xFF93C5FD),
    neutralText: Color(0xFF9AA8BF),
    successSoft: Color(0xFF123524),
    infoSoft: Color(0xFF1E2F55),
    warningSoft: Color(0xFF3A2D10),
    errorSoft: Color(0xFF3A1A1F),
    neutralSoft: Color(0xFF24304A),
    female: Color(0xFFF472B6),
    femaleText: Color(0xFFF9A8D4),
    tint: 0.15,
    shadow: Color(0x73000000),
    snackSuccess: Color(0xFF4ADE80),
    snackError: Color(0xFFFCA5A5),
    snackWarning: Color(0xFFFBBF24),
    snackInfo: Color(0xFF93C5FD),
    avatars: [
      ToneColors(Color(0xFF1E2F55), Color(0xFF93C5FD)),
      ToneColors(Color(0xFF2E2350), Color(0xFFC4B5FD)),
      ToneColors(Color(0xFF123524), Color(0xFF86EFAC)),
      ToneColors(Color(0xFF3A2D10), Color(0xFFFCD34D)),
      ToneColors(Color(0xFF3A1A1F), Color(0xFFFCA5A5)),
    ],
    subjects: [
      SubjectColor(color: Color(0xFF3B82F6), text: Color(0xFF60A5FA)),
      SubjectColor(color: Color(0xFFA78BFA), text: Color(0xFFC4B5FD)),
      SubjectColor(color: Color(0xFF22D3EE), text: Color(0xFF67E8F9)),
      SubjectColor(color: Color(0xFF94A3B8), text: Color(0xFFCBD5E1)),
    ],
  );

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
