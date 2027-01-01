import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Scrolls the list around the widget of [key] until that widget is at the top of the view, so a
/// tap on a counter can bring up its section ("1 unmarked" → "Needs attention"). Glides with
/// [AppMotion.scroll], jumps when animations are off. Does nothing when the widget is not built (a
/// lazy list builds only the rows near the view).
Future<void> scrollToWidget(GlobalKey key) async {
  final context = key.currentContext;
  if (context == null) return;
  await Scrollable.ensureVisible(
    context,
    duration: AppMotion.resolve(context, AppMotion.scroll),
    curve: AppMotion.standard,
  );
}
