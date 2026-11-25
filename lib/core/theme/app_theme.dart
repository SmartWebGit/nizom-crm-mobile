import 'package:animations/animations.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';
import 'reduced_motion_page_transitions.dart';

/// Light and dark themes of the new design (DESIGN.md). Screens never use raw colors: they read
/// `Theme.of(context).colorScheme` and `context.appColors`.
///
/// Where the design departs from the web palette (and why) is listed in DESIGN.md: the font is
/// Onest, secondary text is darker in light mode, the dark-mode button fill is `#2563EB`.
abstract final class AppTheme {
  static final ThemeData light = _build(_lightScheme, AppColors.light);
  static final ThemeData dark = _build(_darkScheme, AppColors.dark);

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF2859B1),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCE6F9),
    onPrimaryContainer: Color(0xFF2859B1),
    secondary: Color(0xFF2859B1),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDCE6F9),
    onSecondaryContainer: Color(0xFF2859B1),
    error: Color(0xFFEF4444),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F172A),
    // Darker than the web's #64748B: that one gives 4.34:1 on the muted background, AA needs 4.5.
    onSurfaceVariant: Color(0xFF5E6E84),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFFFFFFF),
    surfaceContainerHigh: Color(0xFFF1F5F9),
    surfaceContainerHighest: Color(0xFFF1F5F9),
    outline: Color(0xFFD1D7DF),
    outlineVariant: Color(0xFFE2E8F0),
    // Snack bars and tooltips: a dark slate plate in both themes (DESIGN.md, "Уведомления").
    inverseSurface: Color(0xFF1E293B),
    onInverseSurface: Color(0xFFF8FAFC),
    inversePrimary: Color(0xFF93C5FD),
    // Dims the screen under a dialog or sheet: slate, not pure black.
    scrim: Color(0x730F172A),
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF3B82F6),
    onPrimary: Color(0xFFFFFFFF),
    // `primary` at 18% over the card color. The old value (#1E293B) was the card color itself, so
    // a selected item disappeared in dark mode.
    primaryContainer: Color(0xFF23395D),
    onPrimaryContainer: Color(0xFF60A5FA),
    secondary: Color(0xFF3B82F6),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFF23395D),
    onSecondaryContainer: Color(0xFF60A5FA),
    error: Color(0xFFEF4444),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFF0F172A),
    onSurface: Color(0xFFF8FAFC),
    onSurfaceVariant: Color(0xFF94A3B8),
    surfaceContainerLowest: Color(0xFF0F172A),
    surfaceContainerLow: Color(0xFF1E293B),
    surfaceContainer: Color(0xFF1E293B),
    surfaceContainerHigh: Color(0xFF1E293B),
    surfaceContainerHighest: Color(0xFF1E293B),
    // Field and chip border; #334155 almost merged with the screen background.
    outline: Color(0xFF475569),
    outlineVariant: Color(0xFF334155),
    // One step lighter than the card, so the snack bar stands out on the dark screen.
    inverseSurface: Color(0xFF334155),
    onInverseSurface: Color(0xFFF8FAFC),
    inversePrimary: Color(0xFF93C5FD),
    scrim: Color(0x9E020617),
  );

  static ThemeData _build(ColorScheme scheme, AppColors colors) {
    final labelStyle = AppTypography.textTheme.labelSmall!;

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: <ThemeExtension<dynamic>>[colors],
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.textTheme.titleMedium?.copyWith(
          color: scheme.onSurface,
        ),
      ),
      // Screens slide in sideways with a fade (Material "shared axis"); iOS keeps its native
      // swipe-back. The package is `animations` (flutter.dev); `fillColor` hides what is behind.
      // Bottom-bar tabs fade through instead (`tabPage` in core/router).
      pageTransitionsTheme: PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: ReducedMotionPageTransitionsBuilder(
            SharedAxisPageTransitionsBuilder(
              transitionType: SharedAxisTransitionType.horizontal,
              fillColor: scheme.surface,
            ),
          ),
          TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
        },
      ),
      // Plain Material bar. The app itself uses `FloatingNavBar`; this keeps a stray
      // `NavigationBar` consistent with it.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colors.primarySoft,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => labelStyle.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.primaryText
                : scheme.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.primaryText
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      // Do not set colors in `filledButtonTheme`: it also applies to `FilledButton.tonal`. The main
      // button gets `primaryFill` in `AppButton`.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colors.primaryText),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primaryFill,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        focusElevation: 3,
        hoverElevation: 3,
        highlightElevation: 3,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgBorder),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainer,
        modalBackgroundColor: scheme.surfaceContainer,
        modalBarrierColor: scheme.scrim,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: scheme.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.sheetBorder,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : scheme.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primaryFill
              : colors.muted,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primaryFill
              : colors.inputBorder,
        ),
      ),
      // Dialogs look like the app's cards: the card color (white in light), the big radius, a
      // section-size title (Material's default is the 28 px metric style) and calm body text.
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        barrierColor: scheme.scrim,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
        titleTextStyle: AppTypography.textTheme.titleMedium?.copyWith(
          color: scheme.onSurface,
        ),
        contentTextStyle: AppTypography.textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.s5,
          0,
          AppSpacing.s5,
          AppSpacing.s5,
        ),
      ),
      // The month calendar of `AppDatePickerField` (it sits in a bottom sheet). The picked day is
      // a `primaryFill` circle with white digits: white on the dark-theme `primary` is too faint.
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
        dayStyle: AppTypography.textTheme.bodyLarge,
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.primaryFill : null,
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          if (states.contains(WidgetState.disabled)) {
            return scheme.onSurfaceVariant.withValues(alpha: 0.5);
          }
          return scheme.onSurface;
        }),
        todayForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : colors.primaryText,
        ),
        todayBackgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.primaryFill : null,
        ),
        todayBorder: BorderSide(color: colors.primaryText),
        yearForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurface,
        ),
        yearBackgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.primaryFill : null,
        ),
      ),
      // Content and icon come from `AppSnackBar` (success, error, info).
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        actionTextColor: scheme.inversePrimary,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
        contentTextStyle: AppTypography.textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
    );
  }
}
