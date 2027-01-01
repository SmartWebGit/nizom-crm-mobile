import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_blocking_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// Canvas sheet "Тосты, окна, шторки": the notices that stay on a screen, a toast of each kind (it
/// shows above the finger) and of each [ToastEvent], the confirmation window of each tone and a
/// sheet. Each plays its sound, so this is
/// the place to hear the results of the set; the touches are in the sections of their widgets.
class KitFeedbackSection extends StatelessWidget {
  const KitFeedbackSection({super.key});

  Widget _pair(Widget a, Widget b) => Row(
    children: [
      Expanded(child: a),
      const SizedBox(width: AppSpacing.s2),
      Expanded(child: b),
    ],
  );

  Widget _toast(BuildContext context, String label, AppTone kind) => AppButton(
    label: label,
    size: AppButtonSize.medium,
    variant: AppButtonVariant.outline,
    onPressed: () => AppToast.show(
      '$label · toast',
      kind: kind,
      messenger: ScaffoldMessenger.maybeOf(context),
    ),
  );

  Widget _event(BuildContext context, String label, ToastEvent event) =>
      AppButton(
        label: label,
        size: AppButtonSize.medium,
        variant: AppButtonVariant.outline,
        onPressed: () => AppToast.show(
          '$label · toast',
          kind: AppTone.success,
          event: event,
          messenger: ScaffoldMessenger.maybeOf(context),
        ),
      );

  Widget _dialog(BuildContext context, String label, AppTone tone) => AppButton(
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
        const AppNotice(message: 'The new dates continue this block.'),
        AppNotice(
          tone: AppTone.warning,
          title: 'No new lesson dates',
          message: 'The journal of past lessons stays open.',
          actionLabel: 'Extend the term',
          onAction: () {},
        ),
        _pair(
          _toast(context, 'Success', AppTone.success),
          _toast(context, 'Error', AppTone.error),
        ),
        _pair(
          _toast(context, 'Warning', AppTone.warning),
          _toast(context, 'Info', AppTone.info),
        ),
        _pair(
          _event(context, 'Money in', ToastEvent.moneyIn),
          _event(context, 'Money out', ToastEvent.moneyOut),
        ),
        _pair(
          _event(context, 'Lesson done', ToastEvent.lessonDone),
          _event(context, 'Removed', ToastEvent.removed),
        ),
        _pair(
          _dialog(context, 'Danger', AppTone.error),
          _dialog(context, 'Warning', AppTone.warning),
        ),
        _pair(
          _dialog(context, 'Success', AppTone.success),
          _dialog(context, 'Info', AppTone.info),
        ),
        AppButton(
          label: 'Open the no-internet window',
          size: AppButtonSize.medium,
          variant: AppButtonVariant.outline,
          onPressed: () => showDialog<void>(
            context: context,
            builder: (dialogContext) => OfflineBlockingDialog(
              isChecking: false,
              onRetry: () => Navigator.of(dialogContext).pop(),
            ),
          ),
        ),
        AppButton(
          label: 'Open a sheet',
          size: AppButtonSize.medium,
          onPressed: () => showAppSheet<void>(
            context,
            builder: (sheetContext) => AppSheetFrame(
              title: 'Unplanned lesson',
              subtitle: 'A lesson on a date outside the schedule.',
              footer: AppButton(
                label: 'Add',
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
              child: const Text(
                'The body scrolls; the button stays on the bottom.',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
