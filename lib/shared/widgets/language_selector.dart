import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';

/// Language switch: flag + short code (`🇷🇺 RU`). Saved on the device and applied at once.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  /// Order and look of the options. A new language is one more line here (plus its ARB file and
  /// its entry in `AppLocales.supported`). Not translated: a language is always shown the same way,
  /// so a person who ended up in the wrong language can still find theirs.
  static const List<_LanguageOption> _options = [
    _LanguageOption(code: 'ru', flag: '🇷🇺', shortName: 'RU'),
    _LanguageOption(code: 'tg', flag: '🇹🇯', shortName: 'TJ'),
    _LanguageOption(code: 'en', flag: '🇬🇧', shortName: 'EN'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider);
    return AppSegmented<String>(
      segments: [
        for (final option in _options)
          AppSegment(
            value: option.code,
            label: '${option.flag} ${option.shortName}',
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
    required this.flag,
    required this.shortName,
  });

  /// Language code of the locale (`tg` for Tajik).
  final String code;
  final String flag;

  /// What people write on a keyboard or a sign: `TJ`, not the ISO language code `tg`.
  final String shortName;
}
