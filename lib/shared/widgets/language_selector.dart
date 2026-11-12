import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';

/// Language switch. Saved on the device and applied at once.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  /// A language is always named in itself, whatever the current app language is, so a person who
  /// ended up in the wrong language can still find theirs. These are not translated.
  static const Map<String, String> _nativeNames = {
    'ru': 'Русский',
    'en': 'English',
    'tg': 'Тоҷикӣ',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider);
    return AppSegmented<String>(
      segments: [
        for (final locale in AppLocales.supported)
          AppSegment(
            value: locale.languageCode,
            label: _nativeNames[locale.languageCode] ??
                locale.languageCode.toUpperCase(),
          ),
      ],
      selected: current.languageCode,
      onChanged: (code) {
        ref.read(localeProvider.notifier).setLocale(Locale(code));
      },
    );
  }
}
