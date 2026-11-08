import 'package:flutter/widgets.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

extension ScreenInsets on BuildContext {
  /// Height of the floating navigation bar (pill + bottom margin), excluding the device safe area.
  static const double floatingBarHeight = 84;

  /// Padding of a scrollable screen body. The bottom part also clears the floating navigation bar,
  /// so the last item is never hidden under it.
  EdgeInsets get screenPadding => EdgeInsets.fromLTRB(
    AppSpacing.screenH,
    AppSpacing.s4,
    AppSpacing.screenH,
    MediaQuery.paddingOf(this).bottom + floatingBarHeight + AppSpacing.s4,
  );
}
