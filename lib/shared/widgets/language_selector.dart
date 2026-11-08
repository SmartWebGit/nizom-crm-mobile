import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';

/// RU / EN / TG switch. Saved on the device and applied at once.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider);
    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [
        for (final locale in AppLocales.supported)
          ButtonSegment(
            value: locale.languageCode,
            label: Text(locale.languageCode.toUpperCase()),
          ),
      ],
      selected: {current.languageCode},
      onSelectionChanged: (selection) {
        ref.read(localeProvider.notifier).setLocale(Locale(selection.first));
      },
    );
  }
}
