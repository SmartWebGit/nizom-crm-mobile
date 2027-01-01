import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_state_fade.dart';

/// The bar over a list of students: "Select" while nothing is ticked yet; in selection mode
/// "Move · N" (the ticked ones go to another group), "Select all" and "Cancel". Transitions
/// smoothly in height and opacity so the list below never jumps.
class StudentSelectionBar extends StatelessWidget {
  const StudentSelectionBar({
    super.key,
    required this.selected,
    required this.onStart,
    required this.onCancel,
    required this.onSelectAll,
    required this.onTransfer,
    this.locked = false,
  });

  /// The ticked ids; `null` = not in selection mode.
  final Set<int>? selected;
  final VoidCallback onStart;
  final VoidCallback onCancel;
  final VoidCallback onSelectAll;
  final VoidCallback onTransfer;

  /// The subscription is paused: moving is shown but explains why it does not work.
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ticked = selected;

    return AnimatedSize(
      duration: AppMotion.resolve(context, AppMotion.base),
      reverseDuration: AppMotion.resolve(context, AppMotion.fast),
      curve: AppMotion.standard,
      alignment: Alignment.topCenter,
      child: AppStateFade(
        state: ticked == null ? 'idle' : 'selecting',
        child: ticked == null
            ? AppButton(
                label: l10n.groupSelect,
                icon: LucideIcons.listChecks,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.small,
                onPressed: onStart,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppButton(
                    label: ticked.isEmpty
                        ? l10n.groupTransferSubmit
                        : l10n.groupTransferMany(ticked.length),
                    icon: LucideIcons.arrowRightLeft,
                    size: AppButtonSize.small,
                    locked: locked,
                    onPressed: ticked.isEmpty ? null : onTransfer,
                  ),
                  const SizedBox(height: AppSpacing.s1h),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: l10n.groupSelectAll,
                          variant: AppButtonVariant.outline,
                          size: AppButtonSize.small,
                          onPressed: onSelectAll,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s1h),
                      Expanded(
                        child: AppButton(
                          label: l10n.cancel,
                          variant: AppButtonVariant.outline,
                          size: AppButtonSize.small,
                          onPressed: onCancel,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
