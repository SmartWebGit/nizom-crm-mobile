import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';

/// Language switch: flag (SVG) + short code (`RU`). Saved on the device and applied at once.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  /// Order and look of the options. A new language is one more line here (plus its ARB file, its
  /// entry in `AppLocales.supported` and its flag in `assets/flags/`). Not translated: a language
  /// is always shown the same way, so a person who ended up in the wrong language can find theirs.
  static const List<_LanguageOption> _options = [
    _LanguageOption(
      code: 'ru',
      flagAsset: 'assets/flags/ru.svg',
      shortName: 'RU',
    ),
    _LanguageOption(
      code: 'tg',
      flagAsset: 'assets/flags/tg.svg',
      shortName: 'TJ',
    ),
    _LanguageOption(
      code: 'en',
      flagAsset: 'assets/flags/en.svg',
      shortName: 'EN',
    ),
  ];

  static const double _flagWidth = 24;
  static const double _flagHeight = 16;
  static const double _flagRadius = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider);
    return AppSegmented<String>(
      segments: [
        for (final option in _options)
          AppSegment(
            value: option.code,
            label: option.shortName,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(_flagRadius),
              child: SvgPicture.asset(
                option.flagAsset,
                width: _flagWidth,
                height: _flagHeight,
                fit: BoxFit.cover,
              ),
            ),
          ),
      ],
      selected: current.languageCode,
      onChanged: (code) {
        ref.read(localeProvider.notifier).setLocale(Locale(code));
      },
    );
  }
}

class _LanguageOption {
  const _LanguageOption({
    required this.code,
    required this.flagAsset,
    required this.shortName,
  });

  /// Language code of the locale (`tg` for Tajik).
  final String code;
  final String flagAsset;

  /// What people write on a keyboard or a sign: `TJ`, not the ISO language code `tg`.
  final String shortName;
}
