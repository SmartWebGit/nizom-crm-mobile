import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_options_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// All sounds, only the important ones (for a lesson) or none. Saved on the phone, applied at once.
class SoundsLevelSheet extends ConsumerWidget {
  const SoundsLevelSheet({super.key});

  static Future<void> show(BuildContext context) =>
      showAppSheet<bool>(context, builder: (_) => const SoundsLevelSheet());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ProfileOptionsSheet<SoundLevel>(
      title: l10n.sounds,
      subtitle: l10n.soundsSubtitle,
      selected: ref.watch(soundsLevelProvider),
      onPicked: ref.read(soundsLevelProvider.notifier).setLevel,
      options: [
        for (final level in SoundLevel.values)
          ProfileOption(
            value: level,
            label: level.label(l10n),
            subtitle: switch (level) {
              SoundLevel.all => null,
              SoundLevel.important => l10n.soundsImportantHint,
              // Off means the app itself: a push still sounds, and only the phone can hush it.
              SoundLevel.off => l10n.soundsOffHint,
            },
            leading: ProfileIconTile(icon: level.icon),
          ),
      ],
    );
  }
}
