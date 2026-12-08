import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main()` after `SharedPreferences.getInstance()`, so settings are readable
/// synchronously and the first frame already has the saved language and theme.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  ),
);

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

/// Whether the person has ever picked the app language on this phone. Until then, without a session,
/// the router opens the language choice before the login.
final languageChosenProvider = NotifierProvider<LanguageChosen, bool>(
  LanguageChosen.new,
);

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

/// The "Sounds" switch of the profile: on by default. Watched by the app, so [AppSounds] knows it
/// from the first frame.
final soundsEnabledProvider = NotifierProvider<SoundsController, bool>(
  SoundsController.new,
);

/// App language, saved on the device. Not sensitive, so SharedPreferences (tokens never go there).
class LocaleController extends Notifier<Locale> {
  static const key = 'locale';

  @override
  Locale build() {
    final code = ref.read(sharedPreferencesProvider).getString(key);
    return AppLocales.supported.firstWhere(
      (locale) => locale.languageCode == code,
      orElse: () => AppLocales.fallback,
    );
  }

  /// Shows the whole app in [locale] without saving it: the language choice redraws itself in the
  /// language the person is pointing at, before they confirm it.
  // ignore: use_setters_to_change_properties, it is an action of the controller, not a field.
  void preview(Locale locale) => state = locale;

  /// Applies [locale] and saves it; from now on the language counts as chosen.
  Future<void> setLocale(Locale locale) async {
    state = locale;
    ref.read(languageChosenProvider.notifier).markChosen();
    await ref
        .read(sharedPreferencesProvider)
        .setString(key, locale.languageCode);
  }
}

class LanguageChosen extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).containsKey(LocaleController.key);

  void markChosen() => state = true;
}

class ThemeModeController extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final name = ref.read(sharedPreferencesProvider).getString(_key);
    return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(sharedPreferencesProvider).setString(_key, mode.name);
  }
}

class SoundsController extends Notifier<bool> {
  static const _key = 'sounds_enabled';

  @override
  bool build() {
    final enabled = ref.read(sharedPreferencesProvider).getBool(_key) ?? true;
    AppSounds.enabled = enabled;
    return enabled;
  }

  Future<void> setEnabled({required bool enabled}) async {
    state = enabled;
    AppSounds.enabled = enabled;
    await ref.read(sharedPreferencesProvider).setBool(_key, enabled);
  }
}
