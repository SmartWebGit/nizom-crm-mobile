import 'package:flutter/widgets.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

extension ScreenInsets on BuildContext {
  /// Padding of a scrollable screen body. The bottom part also clears the floating navigation bar
  /// (the shell reports its height through `MediaQuery`), so the last item is never hidden under it.
  EdgeInsets get screenPadding => EdgeInsets.fromLTRB(
    AppSpacing.screenH,
    AppSpacing.s4,
    AppSpacing.screenH,
    MediaQuery.paddingOf(this).bottom + AppSpacing.s4,
  );
}
