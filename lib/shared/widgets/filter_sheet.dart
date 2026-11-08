import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

import 'app_button.dart';

/// Content of the filter bottom sheet: title, the filter fields, and the pair of buttons at the
/// bottom (tonal "Cancel" + primary "Apply"), as in the reference kit.
///
/// Open it with [FilterSheet.show]. Cancel closes the sheet; [onApply] must read the draft values
/// and close the sheet itself (`Navigator.of(context).pop()`), because only the caller knows
/// whether the input is valid. Labels come from the caller's l10n.
class FilterSheet extends StatelessWidget {
  const FilterSheet({
    super.key,
    required this.title,
    required this.child,
    required this.cancelLabel,
    required this.applyLabel,
    required this.onApply,
  });

  final String title;

  /// The filter fields, usually a `Column` of [AppSelect]s.
  final Widget child;
  final String cancelLabel;
  final String applyLabel;
  final VoidCallback onApply;

  /// Opens [builder]'s result (a [FilterSheet]) as a bottom sheet that rises above the keyboard.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          0,
          AppSpacing.screenH,
          AppSpacing.s4 + keyboardHeight,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.s4),
              child,
              const SizedBox(height: AppSpacing.s5),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: cancelLabel,
                      variant: AppButtonVariant.tonal,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: AppButton(label: applyLabel, onPressed: onApply),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
