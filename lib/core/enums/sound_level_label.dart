import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Name and icon of a [SoundLevel]: the row of the profile and its sheet say the same.
extension SoundLevelLabel on SoundLevel {
  String label(AppLocalizations l10n) => switch (this) {
    SoundLevel.all => l10n.soundsAll,
    SoundLevel.important => l10n.soundsImportant,
    SoundLevel.off => l10n.soundsOff,
  };

  IconData get icon => switch (this) {
    SoundLevel.all => LucideIcons.volume2,
    SoundLevel.important => LucideIcons.volume1,
    SoundLevel.off => LucideIcons.volumeOff,
  };
}
