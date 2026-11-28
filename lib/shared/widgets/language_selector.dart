import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_flag.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// Language switch: flag (SVG) + the language's own name (`Русский`). Saved on the device and
/// applied at once. The options come from [LanguageOption.all].
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider);
    return AppSegmented<String>(
      segments: [
        for (final option in LanguageOption.all)
          AppSegment(
            value: option.code,
            label: option.nativeName,
            leading: LanguageFlag(asset: option.flagAsset),
          ),
      ],
      selected: current.languageCode,
      onChanged: (code) {
        ref.read(localeProvider.notifier).setLocale(Locale(code));
      },
    );
  }
}
