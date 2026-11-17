import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';

/// Light / dark / follow-the-system switch with sun, moon and computer icons. Saved on the device.
class ThemeModeSelector extends ConsumerWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeModeProvider);
    final l10n = context.l10n;
    return AppSegmented<ThemeMode>(
      segments: [
        AppSegment(
          value: ThemeMode.light,
          label: l10n.themeLight,
          icon: Icons.light_mode_outlined,
        ),
        AppSegment(
          value: ThemeMode.dark,
          label: l10n.themeDark,
          icon: Icons.dark_mode_outlined,
        ),
        AppSegment(
          value: ThemeMode.system,
          label: l10n.themeSystem,
          icon: Icons.computer_outlined,
        ),
      ],
      selected: current,
      onChanged: (mode) {
        ref.read(themeModeProvider.notifier).setThemeMode(mode);
      },
    );
  }
}
