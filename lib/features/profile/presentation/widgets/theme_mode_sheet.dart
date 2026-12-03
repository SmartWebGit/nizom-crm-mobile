import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_options_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// Name and icon of a theme: the row of the profile and the sheet say the same.
extension ThemeModeLook on ThemeMode {
  String label(AppLocalizations l10n) => switch (this) {
    ThemeMode.light => l10n.themeLight,
    ThemeMode.dark => l10n.themeDark,
    ThemeMode.system => l10n.themeSystem,
  };

  IconData get icon => switch (this) {
    ThemeMode.light => LucideIcons.sun,
    ThemeMode.dark => LucideIcons.moon,
    ThemeMode.system => LucideIcons.smartphone,
  };
}

/// Light, dark or as on the phone. Saved on the phone, applied at once.
class ThemeModeSheet extends ConsumerWidget {
  const ThemeModeSheet({super.key});

  static Future<void> show(BuildContext context) =>
      showAppSheet<void>(context, builder: (_) => const ThemeModeSheet());

  static const _order = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ProfileOptionsSheet<ThemeMode>(
      title: l10n.theme,
      subtitle: l10n.themeSubtitle,
      selected: ref.watch(themeModeProvider),
      onPicked: ref.read(themeModeProvider.notifier).setThemeMode,
      options: [
        for (final mode in _order)
          ProfileOption(
            value: mode,
            label: mode.label(l10n),
            subtitle: mode == ThemeMode.system ? l10n.themeSystemHint : null,
            leading: ProfileIconTile(icon: mode.icon),
          ),
      ],
    );
  }
}
