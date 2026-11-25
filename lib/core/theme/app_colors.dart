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

/// Colors that the Material [ColorScheme] has no slot for (statuses, fills, subjects). Values:
/// DESIGN.md, section "Цвета". Read them with `context.appColors`.
///
/// Why separate "fill" and "text" colors: a status color that works as a fill (`success`) is often
/// too light for small text on its own tint, so text uses `successText` and friends.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.muted,
    required this.skeleton,
    required this.inputBorder,
    required this.primaryFill,
    required this.primaryText,
    required this.primarySoft,
    required this.errorFill,
    required this.successText,
    required this.warningText,
    required this.errorText,
    required this.neutral,
    required this.neutralText,
    required this.female,
    required this.femaleText,
    required this.tint,
    required this.shadow,
    required this.snackSuccess,
    required this.snackError,
    required this.subjects,
  });

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;

  /// Quiet background: filled chips, the track of a segmented control.
  final Color muted;

  /// Skeleton loading blocks (high enough contrast on both surface and card).
  final Color skeleton;

  /// Border of text fields and chips (a bit darker than the card border).
  final Color inputBorder;

  /// Fill of the main button, FAB, hero card and logo (white text on top). In dark mode it is
  /// darker than `ColorScheme.primary`, because white on `#3B82F6` is too low in contrast.
  final Color primaryFill;

  /// Accent for text and icons on the screen background (links, active tab label).
  final Color primaryText;

  /// Soft accent background: selected chip, active nav item, tonal button.
  final Color primarySoft;

  /// Fill of the danger button (white text on top). `ColorScheme.error` stays for icons/borders.
  final Color errorFill;

  final Color successText;
  final Color warningText;
  final Color errorText;

  /// Neutral status ("Excused") and its text color.
  final Color neutral;
  final Color neutralText;

  /// Pink badge tokens reserved solely for the Female `GenderBadge`.
  final Color female;
  final Color femaleText;

  /// Opacity of a status color used as a badge background (0.10 light, 0.15 dark).
  final double tint;

  /// Shadow of floating panels (nav bar, FAB): `0 4 16` at 10% light, `0 6 20` at 45% dark.
  final Color shadow;

  /// Icons of a success / error snack bar, drawn on `ColorScheme.inverseSurface` (a dark slate
  /// plate in both themes), so the same light shades serve both.
  final Color snackSuccess;
  final Color snackError;

  /// Four subject colors, in the order of DESIGN.md: 0 blue, 1 violet, 2 teal, 3 slate (other).
  final List<SubjectColor> subjects;

  /// Subject color by slot. Which subject gets which slot is decided once, by `subjectId`, in the
  /// feature code, never by the subject name.
  SubjectColor subject(int slot) => subjects[slot % subjects.length];

  /// A status color as a soft badge background.
  Color tinted(Color color) => color.withValues(alpha: tint);

  static const AppColors light = AppColors(
    success: Color(0xFF16A34A),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFFD97706),
    onWarning: Color(0xFFFFFFFF),
    muted: Color(0xFFF1F5F9),
    skeleton: Color(0xFFCBD5E1),
    inputBorder: Color(0xFFD1D7DF),
    primaryFill: Color(0xFF2859B1),
    primaryText: Color(0xFF2859B1),
    primarySoft: Color(0xFFDCE6F9),
    errorFill: Color(0xFFDC2626),
    successText: Color(0xFF147738),
    // The web's #B45309 gives 4.50:1 on the warning tint: too close to the AA limit.
    warningText: Color(0xFFB24F08),
    errorText: Color(0xFFB91C1C),
    neutral: Color(0xFF64748B),
    neutralText: Color(0xFF475569),
    female: Color(0xFFDB2777),
    femaleText: Color(0xFFBE185D),
    tint: 0.10,
    shadow: Color(0x1A0F172A),
    snackSuccess: Color(0xFF4ADE80),
    snackError: Color(0xFFF87171),
    subjects: [
      SubjectColor(color: Color(0xFF4169E1), text: Color(0xFF2859B1)),
      SubjectColor(color: Color(0xFF8B5CF6), text: Color(0xFF6D28D9)),
      SubjectColor(color: Color(0xFF0891B2), text: Color(0xFF0C6A84)),
      SubjectColor(color: Color(0xFF64748B), text: Color(0xFF475569)),
    ],
  );

  static const AppColors dark = AppColors(
    success: Color(0xFF22C55E),
    onSuccess: Color(0xFF0F172A),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF0F172A),
    muted: Color(0xFF1E293B),
    skeleton: Color(0xFF475569),
    inputBorder: Color(0xFF475569),
    primaryFill: Color(0xFF2563EB),
    primaryText: Color(0xFF60A5FA),
    primarySoft: Color(0x2E3B82F6),
    errorFill: Color(0xFFDC2626),
    successText: Color(0xFF22C55E),
    warningText: Color(0xFFFBBF24),
    errorText: Color(0xFFF87171),
    neutral: Color(0xFF94A3B8),
    neutralText: Color(0xFFCBD5E1),
    female: Color(0xFFF472B6),
    femaleText: Color(0xFFF9A8D4),
    tint: 0.15,
    shadow: Color(0x73000000),
    snackSuccess: Color(0xFF4ADE80),
    snackError: Color(0xFFF87171),
    subjects: [
      SubjectColor(color: Color(0xFF3B82F6), text: Color(0xFF60A5FA)),
      SubjectColor(color: Color(0xFFA78BFA), text: Color(0xFFC4B5FD)),
      SubjectColor(color: Color(0xFF22D3EE), text: Color(0xFF67E8F9)),
      SubjectColor(color: Color(0xFF94A3B8), text: Color(0xFFCBD5E1)),
    ],
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? muted,
    Color? skeleton,
    Color? inputBorder,
    Color? primaryFill,
    Color? primaryText,
    Color? primarySoft,
    Color? errorFill,
    Color? successText,
    Color? warningText,
    Color? errorText,
    Color? neutral,
    Color? neutralText,
    Color? female,
    Color? femaleText,
    double? tint,
    Color? shadow,
    Color? snackSuccess,
    Color? snackError,
    List<SubjectColor>? subjects,
  }) {
    return AppColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      muted: muted ?? this.muted,
      skeleton: skeleton ?? this.skeleton,
      inputBorder: inputBorder ?? this.inputBorder,
      primaryFill: primaryFill ?? this.primaryFill,
      primaryText: primaryText ?? this.primaryText,
      primarySoft: primarySoft ?? this.primarySoft,
      errorFill: errorFill ?? this.errorFill,
      successText: successText ?? this.successText,
      warningText: warningText ?? this.warningText,
      errorText: errorText ?? this.errorText,
      neutral: neutral ?? this.neutral,
      neutralText: neutralText ?? this.neutralText,
      female: female ?? this.female,
      femaleText: femaleText ?? this.femaleText,
      tint: tint ?? this.tint,
      shadow: shadow ?? this.shadow,
      snackSuccess: snackSuccess ?? this.snackSuccess,
      snackError: snackError ?? this.snackError,
      subjects: subjects ?? this.subjects,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      primaryFill: Color.lerp(primaryFill, other.primaryFill, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      errorFill: Color.lerp(errorFill, other.errorFill, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      warningText: Color.lerp(warningText, other.warningText, t)!,
      errorText: Color.lerp(errorText, other.errorText, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      neutralText: Color.lerp(neutralText, other.neutralText, t)!,
      female: Color.lerp(female, other.female, t)!,
      femaleText: Color.lerp(femaleText, other.femaleText, t)!,
      tint: lerpDouble(tint, other.tint, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      snackSuccess: Color.lerp(snackSuccess, other.snackSuccess, t)!,
      snackError: Color.lerp(snackError, other.snackError, t)!,
      subjects: [
        for (var i = 0; i < subjects.length; i++)
          SubjectColor.lerp(subjects[i], other.subjects[i], t),
      ],
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
