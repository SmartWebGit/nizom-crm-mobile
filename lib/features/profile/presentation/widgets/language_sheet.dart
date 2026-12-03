import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_options_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_flag.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// The language of the app: flag and the language's own name. Saved on the phone, applied at once.
class LanguageSheet extends ConsumerWidget {
  const LanguageSheet({super.key});

  static Future<void> show(BuildContext context) =>
      showAppSheet<void>(context, builder: (_) => const LanguageSheet());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.read(localeProvider.notifier);
    return ProfileOptionsSheet<String>(
      title: context.l10n.language,
      subtitle: context.l10n.languageSubtitle,
      selected: ref.watch(localeProvider).languageCode,
      onPicked: (code) => locale.setLocale(Locale(code)),
      options: [
        for (final option in LanguageOption.all)
          ProfileOption(
            value: option.code,
            label: option.nativeName,
            leading: LanguageFlag(asset: option.flagAsset),
          ),
      ],
    );
  }
}
