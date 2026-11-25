import 'package:flutter/material.dart';

/// Opens [builder] as the app's bottom sheet, the same way everywhere:
/// - from the root navigator, so the floating bottom bar never covers the sheet;
/// - with the drag handle on top;
/// - as tall as its content, up to almost the whole screen (long forms scroll inside).
///
/// The look (color, radius, dimmed background) comes from `bottomSheetTheme`.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: builder,
  );
}
