import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// "Save" with an empty or wrong field: the error buzz and the `warning` sound, once for the whole
/// form and once for a double tap. `validateForm` and the pickers give it by themselves; call it
/// where a form checks its fields on its own.
void invalidFormFeedback() {
  final now = _clock.elapsed;
  final last = _toldAt;
  if (last != null && now - last < AppMotion.shake) return;
  _toldAt = now;
  AppHaptics.error();
  AppSounds.play(AppSound.warning);
}

final _clock = Stopwatch()..start();
Duration? _toldAt;

/// The server (or the phone) refused what the form sent, and the reason is on the form
/// (`AppErrorPlate`), not in a toast: the error buzz and the `error` sound. `SheetSubmit` gives it by
/// itself; call it in a form that sends on its own.
void refusedFormFeedback() {
  AppHaptics.error();
  AppSounds.play(AppSound.error);
}

/// A part of what was sent did not go through, and the list of the refusals opens instead of a
/// warning toast: the `warning` sound, as the toast has.
void partlyRefusedFeedback() => AppSounds.play(AppSound.warning);
