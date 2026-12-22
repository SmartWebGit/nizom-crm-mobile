import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';

/// On/off switch of a setting: the theme's Material switch plus a tick and the sound of its new
/// state when the user flips it. [onChanged] null shows it disabled (no rights,
/// read-only, request running).
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Switch(
      value: value,
      onChanged: onChanged == null
          ? null
          : (next) {
              AppHaptics.tick();
              onChanged(next);
              AppSounds.play(next ? AppSound.on : AppSound.off);
            },
    );
  }
}
