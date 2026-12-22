import 'package:animations/animations.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_typography.dart';
import 'package:nizom_crm_mobile/core/theme/reduced_motion_page_transitions.dart';

/// Light and dark themes of the tactile UI kit (DESIGN.md). Screens never use raw colors: they read
/// `Theme.of(context).colorScheme` and `context.appColors`.
///
/// Where the design departs from the canvas (and why) is listed in DESIGN.md: Tajik letters come from
/// Onest (Manrope has none), the green fill is darker and amber carries dark icons (contrast).
abstract final class AppTheme {
  static final ThemeData light = _build(_lightScheme, AppColors.light);
  static final ThemeData dark = _build(_darkScheme, AppColors.dark);

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF2563EB),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEAF1FF),
    onPrimaryContainer: Color(0xFF1E4BB8),
    secondary: Color(0xFF2563EB),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFEAF1FF),
    onSecondaryContainer: Color(0xFF1E4BB8),
    error: Color(0xFFDC2626),
    onError: Color(0xFFFFFFFF),
    // The screen is grey-blue, cards are white: a card stands out by its face and border.
    surface: Color(0xFFF2F5FA),
    onSurface: Color(0xFF0F172A),
    onSurfaceVariant: Color(0xFF5B6B82),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFFFFFFF),
    surfaceContainerHigh: Color(0xFFF2F5FA),
    surfaceContainerHighest: Color(0xFFE8ECF2),
    outline: Color(0xFFC9D3E1),
    outlineVariant: Color(0xFFE1E7F0),
    // Toasts: a dark slate plate (DESIGN.md, "Компоненты").
    inverseSurface: Color(0xFF0F172A),
    onInverseSurface: Color(0xFFFFFFFF),
    inversePrimary: Color(0xFF93C5FD),
    // Dims the screen under a dialog or sheet: slate, not pure black.
    scrim: Color(0x730F172A),
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF3B82F6),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF1E2F55),
    onPrimaryContainer: Color(0xFF93C5FD),
    secondary: Color(0xFF3B82F6),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFF1E2F55),
    onSecondaryContainer: Color(0xFF93C5FD),
    error: Color(0xFFEF4444),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFF0E1626),
    onSurface: Color(0xFFEEF2F8),
    onSurfaceVariant: Color(0xFF9AA8BF),
    surfaceContainerLowest: Color(0xFF0E1626),
    surfaceContainerLow: Color(0xFF141E31),
    surfaceContainer: Color(0xFF1A2438),
    surfaceContainerHigh: Color(0xFF24304A),
    surfaceContainerHighest: Color(0xFF2A3650),
    outline: Color(0xFF3A4763),
    outlineVariant: Color(0xFF2A3650),
    // One step lighter than the card, so the toast stands out on the dark screen.
    inverseSurface: Color(0xFF334155),
    onInverseSurface: Color(0xFFFFFFFF),
    inversePrimary: Color(0xFF93C5FD),
    scrim: Color(0x9E020617),
  );

  static ThemeData _build(ColorScheme scheme, AppColors colors) {
    // Component themes get the family too: a raw `TextStyle` from the scale has none and would fall
    // back to the platform font (Roboto) in app bars, dialogs and snack bars.
    final text = AppTypography.textTheme.apply(
      fontFamily: AppTypography.fontFamily,
      fontFamilyFallback: AppTypography.fontFamilyFallback,
    );
    final labelStyle = text.bodySmall!.copyWith(fontWeight: FontWeight.w700);

    OutlineInputBorder fieldBorder(
      Color color, {
      double width = AppSizes.border,
    }) => OutlineInputBorder(
      borderRadius: AppRadius.mdBorder,
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      fontFamilyFallback: AppTypography.fontFamilyFallback,
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      cardColor: colors.card,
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
        titleTextStyle: text.titleMedium?.copyWith(color: scheme.onSurface),
      ),
      // Screens slide in sideways with a fade (Material "shared axis"); iOS keeps its native
      // swipe-back. The package is `animations` (flutter.dev); `fillColor` hides what is behind.
      // Bottom-bar sections follow the finger instead (`SectionPages`).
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
      // Plain Material bar. The app itself uses `AppNavBar`; this keeps a stray `NavigationBar`
      // consistent with it.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.card,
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
      // Do not set colors in `filledButtonTheme`: it also applies to `FilledButton.tonal`. The app's
      // buttons are `AppButton` (face + edge). No `enableFeedback`: it is the phone's own click, a
      // foreign voice among the app's sounds.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primaryText,
          textStyle: text.labelMedium,
          enableFeedback: false,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurface,
          enableFeedback: false,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primaryFill,
        foregroundColor: colors.onSuccess,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgBorder),
      ),
      // Fields: white face, 1.5 px border, blue border on focus (the ring is drawn by
      // `AppTextField`), a pink face and red border on error (DESIGN.md, "Поле ввода").
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.error)
              ? colors.fieldErrorFill
              : colors.field,
        ),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        errorStyle: labelStyle.copyWith(color: colors.errorText),
        helperStyle: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s3,
        ),
        border: fieldBorder(colors.inputBorder),
        enabledBorder: fieldBorder(colors.inputBorder),
        disabledBorder: fieldBorder(scheme.outlineVariant),
        focusedBorder: fieldBorder(scheme.primary),
        errorBorder: fieldBorder(colors.fieldErrorBorder),
        focusedErrorBorder: fieldBorder(colors.fieldErrorBorder),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primaryFill,
        linearTrackColor: colors.track,
        circularTrackColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.card,
        modalBackgroundColor: colors.card,
        modalBarrierColor: scheme.scrim,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: colors.disabledFill,
        dragHandleSize: const Size(40, 5),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.sheetBorder,
        ),
      ),
      // 52 x 32 track, a white 26 knob; off track is the "disabled" grey of the kit.
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primaryFill
              : colors.disabledFill,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        thumbIcon: const WidgetStatePropertyAll(null),
      ),
      // Dialogs look like the app's cards: the card color, radius 20, an 18/800 title and calm body
      // text. `showConfirmDialog` adds the icon tile and the two equal buttons.
      dialogTheme: DialogThemeData(
        backgroundColor: colors.card,
        surfaceTintColor: Colors.transparent,
        barrierColor: scheme.scrim,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
        titleTextStyle: text.titleMedium?.copyWith(color: scheme.onSurface),
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.s4h,
          0,
          AppSpacing.s4h,
          AppSpacing.s4h,
        ),
      ),
      // A stray SnackBar looks like the toast: dark plate, radius 12. The app shows `AppToast`.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        actionTextColor: scheme.inversePrimary,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: colors.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgBorder,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        textStyle: text.bodyMedium?.copyWith(color: scheme.onSurface),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: AppRadius.smBorder,
        ),
        textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: text.titleSmall?.copyWith(color: scheme.onSurface),
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        iconColor: scheme.onSurfaceVariant,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.smBorder),
        side: BorderSide(color: colors.inputBorder, width: AppSizes.border),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primaryFill
              : Colors.transparent,
        ),
      ),
    );
  }
}
