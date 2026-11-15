/// One language of the app as people see it in a language switch: its flag, its short code and
/// its own name.
///
/// Both switches read this list (`LanguageSelector`, the full-width one in the profile, and
/// `LanguageMenuButton`, the compact one on the login screen), so a new language is added in one
/// place: one more line in [all], plus its ARB file, its entry in `AppLocales.supported` and its
/// flag in `assets/flags/`.
///
/// Nothing here is translated: a language is always shown the same way, so a person who ended up
/// in the wrong language can still find theirs.
class LanguageOption {
  const LanguageOption({
    required this.code,
    required this.flagAsset,
    required this.shortName,
    required this.nativeName,
  });

  /// Language code of the locale (`tg` for Tajik).
  final String code;
  final String flagAsset;

  /// What people write on a keyboard or a sign: `TJ`, not the ISO language code `tg`.
  final String shortName;

  /// The language's name in that language: `Русский`, `Тоҷикӣ`, `English`.
  final String nativeName;

  /// Order and look of the options.
  static const List<LanguageOption> all = [
    LanguageOption(
      code: 'ru',
      flagAsset: 'assets/flags/ru.svg',
      shortName: 'RU',
      nativeName: 'Русский',
    ),
    LanguageOption(
      code: 'tg',
      flagAsset: 'assets/flags/tg.svg',
      shortName: 'TJ',
      nativeName: 'Тоҷикӣ',
    ),
    LanguageOption(
      code: 'en',
      flagAsset: 'assets/flags/en.svg',
      shortName: 'EN',
      nativeName: 'English',
    ),
  ];

  /// The option of [languageCode]; the first one (Russian, the default) for an unknown code.
  static LanguageOption byCode(String languageCode) {
    return all.firstWhere(
      (option) => option.code == languageCode,
      orElse: () => all.first,
    );
  }
}
