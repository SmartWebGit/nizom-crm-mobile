import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_shake.dart';

/// Checks the form under [formKey] before it is sent. When a field is wrong it does not stay
/// silent: the wrong fields shake, the phone gives the error buzz with the `warning` sound, and a
/// field scrolled out above is brought back into view. Pickers (`AppSelect`, dates, time) are not
/// form fields: their error comes from the caller's state, so the ones that show an error right now
/// shake and buzz too (the first time they shake by themselves when the error appears). Returns
/// whether the form's own fields are valid; a picker's error is for the caller to check.
///
/// Use it instead of `validateForm(formKey)` on "Save"; checking while the user types
/// stays a plain `validate()`.
bool validateForm(GlobalKey<FormState> formKey) {
  final form = formKey.currentState;
  if (form == null) return false;
  final invalid = form.validateGranularly();
  final pickers = _wrongPickers(formKey.currentContext);
  if (invalid.isEmpty && pickers.isEmpty) return true;

  // A double tap on "Save" buzzes and sounds once, not twice in a row.
  final now = DateTime.now(); // design-ok: a timer between two taps, not a date
  if (now.difference(_lastAlarm) >= AppMotion.shake) {
    _lastAlarm = now;
    AppHaptics.error();
    AppSounds.warning();
  }
  for (final field in invalid) {
    field.context.findAncestorStateOfType<AppShakeState>()?.shake();
  }
  for (final picker in pickers) {
    picker.shake();
  }
  if (invalid.isEmpty) return true;
  // Fields register top to bottom, so the first one is the highest wrong field. Scroll after the
  // frame, when its error line is laid out under it.
  final first = invalid.first.context;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!first.mounted) return;
    Scrollable.ensureVisible(
      first,
      duration: AppMotion.resolve(first, AppMotion.slow),
      curve: AppMotion.curve,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
  });
  return false;
}

/// The pickers under [root] that show an error now, top to bottom.
List<AppPickerFieldState> _wrongPickers(BuildContext? root) {
  final found = <AppPickerFieldState>[];
  void visit(Element element) {
    if (element is StatefulElement) {
      final state = element.state;
      if (state is AppPickerFieldState && state.hasError) found.add(state);
    }
    element.visitChildren(visit);
  }

  (root as Element?)?.visitChildren(visit);
  return found;
}

DateTime _lastAlarm = DateTime.fromMillisecondsSinceEpoch(0);
