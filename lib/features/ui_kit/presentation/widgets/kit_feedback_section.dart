import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

/// Canvas sheet "Тосты, окна, шторки": a toast of each kind (it shows above the finger), the
/// confirmation window of each tone and a sheet.
class KitFeedbackSection extends StatelessWidget {
  const KitFeedbackSection({super.key});

  Widget _pair(Widget a, Widget b) => Row(
    children: [
      Expanded(child: a),
      const SizedBox(width: AppSpacing.s2),
      Expanded(child: b),
    ],
  );

  Widget _toast(BuildContext context, String label, AppToastKind kind) =>
      AppButton(
        label: label,
        size: AppButtonSize.medium,
        variant: AppButtonVariant.outline,
        onPressed: () => AppToast.show(
          '$label · toast',
          kind: kind,
          messenger: ScaffoldMessenger.maybeOf(context),
        ),
      );

  Widget _dialog(BuildContext context, String label, ConfirmTone tone) =>
      AppButton(
        label: label,
        size: AppButtonSize.medium,
        variant: AppButtonVariant.outline,
        onPressed: () => showConfirmDialog(
          context,
          title: 'Cancel the lesson?',
          message: 'The lesson with its grades and attendance will be removed.',
          confirmLabel: 'Confirm',
          tone: tone,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return KitSection(
      title: 'Toasts, windows, sheets',
      children: [
        _pair(
          _toast(context, 'Success', AppToastKind.success),
          _toast(context, 'Error', AppToastKind.error),
        ),
        _pair(
          _toast(context, 'Warning', AppToastKind.warning),
          _toast(context, 'Info', AppToastKind.info),
        ),
        _pair(
          _dialog(context, 'Danger', ConfirmTone.danger),
          _dialog(context, 'Warning', ConfirmTone.warning),
        ),
        _pair(
          _dialog(context, 'Success', ConfirmTone.success),
          _dialog(context, 'Info', ConfirmTone.info),
        ),
        AppButton(
          label: 'Open a sheet',
          size: AppButtonSize.medium,
          onPressed: () => showAppSheet<void>(
            context,
            builder: (sheetContext) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  0,
                  AppSpacing.s4,
                  AppSpacing.s4,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppSheetHeader(
                      title: 'Unplanned lesson',
                      subtitle: 'A lesson on a date outside the schedule.',
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    AppButton(
                      label: 'Add',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
