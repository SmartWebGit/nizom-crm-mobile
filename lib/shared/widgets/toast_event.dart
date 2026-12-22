import 'package:nizom_crm_mobile/core/sound/app_sound.dart';

/// What a success toast reports. It chooses the sound, so that "deleted" is not as cheerful as
/// "saved" and a payment is heard as a payment (DESIGN.md, "Движение, вибро и звук").
enum ToastEvent {
  /// Created, saved, sent, approved: most toasts, the default.
  saved(AppSound.success),

  /// Deleted, cancelled, taken out, given back.
  removed(AppSound.removed),

  /// Everybody at the lesson is marked, or lessons are marked as held.
  lessonDone(AppSound.lesson),

  /// A payment, an income.
  moneyIn(AppSound.moneyIn),

  /// A refund, an expense, a salary.
  moneyOut(AppSound.moneyOut),

  /// A switch is saved. The switch has sounded under the finger, so the toast is silent.
  switched(null);

  const ToastEvent(this.sound);

  final AppSound? sound;
}
