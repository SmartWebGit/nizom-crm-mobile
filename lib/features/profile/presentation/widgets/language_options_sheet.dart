import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_options_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_flag.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// A choice of one language: its flag and its own name. What the language is for (the app, the
/// branch's SMS) is said by [title] and [subtitle].
class LanguageOptionsSheet extends StatelessWidget {
  const LanguageOptionsSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onPicked,
  });

  final String title;
  final String subtitle;

  /// Code of the picked language: `ru`, `tg`, `en`.
  final String selected;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    return ProfileOptionsSheet<String>(
      title: title,
      subtitle: subtitle,
      selected: selected,
      onPicked: onPicked,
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
