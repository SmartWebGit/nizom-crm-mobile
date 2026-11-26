import 'package:flutter/widgets.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

extension ScreenInsets on BuildContext {
  /// Padding of a scrollable screen body: the screen edge (12) on the sides, 16 on top and, at the
  /// bottom, the device safe area plus 16. The navigation bar (`AppNavBar`) is a solid strip that
  /// takes its own space, so nothing scrolls under it.
  EdgeInsets get screenPadding => EdgeInsets.fromLTRB(
    AppSpacing.screenH,
    AppSpacing.s4,
    AppSpacing.screenH,
    MediaQuery.paddingOf(this).bottom + AppSpacing.s4,
  );
}
