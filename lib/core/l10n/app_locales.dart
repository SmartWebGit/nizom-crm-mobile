import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Languages of the app. Russian is the default, same as on the web.
abstract final class AppLocales {
  static const Locale ru = Locale('ru');
  static const Locale en = Locale('en');
  static const Locale tg = Locale('tg');

  static const Locale fallback = ru;
  static const List<Locale> supported = [ru, en, tg];

  /// Flutter ships Material/Cupertino/Widgets strings (tooltips, date pickers, copy/paste menu) for
  /// many languages, but not for Tajik. Without a fallback, any `TextField` throws "No
  /// MaterialLocalizations found" in `tg`. Our own texts still come from `app_tg.arb`.
  static final List<LocalizationsDelegate<dynamic>> delegates = [
    AppLocalizations.delegate,
    const _TajikFallbackDelegate<MaterialLocalizations>(
      GlobalMaterialLocalizations.delegate,
    ),
    const _TajikFallbackDelegate<CupertinoLocalizations>(
      GlobalCupertinoLocalizations.delegate,
    ),
    const _TajikFallbackDelegate<WidgetsLocalizations>(
      GlobalWidgetsLocalizations.delegate,
    ),
  ];
}

/// Serves Russian framework strings (same Cyrillic script) when the app language is Tajik.
class _TajikFallbackDelegate<T> extends LocalizationsDelegate<T> {
  const _TajikFallbackDelegate(this._base);

  final LocalizationsDelegate<T> _base;

  static bool _isTajik(Locale locale) => locale.languageCode == 'tg';

  @override
  bool isSupported(Locale locale) =>
      _isTajik(locale) || _base.isSupported(locale);

  @override
  Future<T> load(Locale locale) =>
      _base.load(_isTajik(locale) ? AppLocales.ru : locale);

  @override
  bool shouldReload(LocalizationsDelegate<T> old) => false;
}

extension AppLocalizationsContext on BuildContext {
  /// Our own strings. `Localizations.of` is used directly so this works whatever the generator's
  /// `nullable-getter` default is.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations)!;
}
