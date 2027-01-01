import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_action_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_action_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_pressable_scale.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';

/// Canvas sheet "Кнопки": every variant and size; "Loading" spins for a moment when pressed.
class KitButtonsSection extends StatefulWidget {
  const KitButtonsSection({super.key});

  @override
  State<KitButtonsSection> createState() => _KitButtonsSectionState();
}

class _KitButtonsSectionState extends State<KitButtonsSection> {
  bool _loading = false;

  Future<void> _load() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) setState(() => _loading = false);
  }

  Widget _pair(Widget a, Widget b) => Row(
    children: [
      Expanded(child: a),
      const SizedBox(width: AppSpacing.s2),
      Expanded(child: b),
    ],
  );

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return KitSection(
      title: 'Buttons · press any',
      children: [
        AppButton(label: 'Primary · 54', onPressed: noop),
        _pair(
          AppButton(
            label: 'Success',
            size: AppButtonSize.medium,
            variant: AppButtonVariant.success,
            onPressed: noop,
          ),
          AppButton(
            label: 'Danger',
            size: AppButtonSize.medium,
            variant: AppButtonVariant.danger,
            onPressed: noop,
          ),
        ),
        _pair(
          AppButton(
            label: 'Outline',
            size: AppButtonSize.medium,
            variant: AppButtonVariant.outline,
            onPressed: noop,
          ),
          AppButton(
            label: 'Secondary',
            size: AppButtonSize.medium,
            variant: AppButtonVariant.secondary,
            onPressed: noop,
          ),
        ),
        _pair(
          AppButton(
            label: 'Danger outline',
            size: AppButtonSize.medium,
            variant: AppButtonVariant.dangerOutline,
            onPressed: noop,
          ),
          AppButton(
            label: 'Loading',
            size: AppButtonSize.medium,
            loading: _loading,
            onPressed: _load,
          ),
        ),
        AppButton(
          label: 'Warning',
          size: AppButtonSize.medium,
          variant: AppButtonVariant.warning,
          onPressed: noop,
        ),
        _pair(
          const AppButton(
            label: 'Disabled',
            size: AppButtonSize.medium,
            onPressed: null,
          ),
          AppButton(
            label: 'Locked',
            size: AppButtonSize.medium,
            locked: true,
            onPressed: noop,
          ),
        ),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppIconButton(
              icon: LucideIcons.plus,
              tooltip: 'Add',
              variant: AppIconButtonVariant.primary,
              onPressed: noop,
            ),
            AppIconButton(
              icon: LucideIcons.chevronLeft,
              tooltip: 'Back',
              onPressed: noop,
            ),
            AppIconButton(
              icon: LucideIcons.x,
              tooltip: 'Close',
              variant: AppIconButtonVariant.secondary,
              onPressed: noop,
            ),
            AppIconButton(
              icon: LucideIcons.bell,
              tooltip: 'Bell',
              badge: 2,
              onPressed: noop,
            ),
            AppIconButton(
              icon: LucideIcons.download,
              tooltip: 'Loading',
              loading: true,
              onPressed: noop,
            ),
            const PhoneCallButton(phone: '+992900000123'),
            AppButton(
              label: 'Small · 32',
              size: AppButtonSize.small,
              variant: AppButtonVariant.success,
              expanded: false,
              onPressed: noop,
            ),
            AppButton(
              label: 'Forgot password?',
              size: AppButtonSize.small,
              variant: AppButtonVariant.text,
              expanded: false,
              onPressed: noop,
            ),
          ],
        ),
        AppActionGrid(
          children: [
            AppActionKey(
              icon: LucideIcons.userRoundPlus,
              label: 'Action key',
              onTap: noop,
            ),
            AppActionKey(
              icon: LucideIcons.circleAlert,
              label: 'Two lines of a longer name',
              tone: AppTone.error,
              onTap: noop,
            ),
            AppActionKey(
              icon: LucideIcons.send,
              label: 'Locked',
              locked: true,
              onTap: noop,
            ),
          ],
        ),
        AppPressableScale(
          onTap: noop,
          child: const AppCard(
            child: Text('AppPressableScale · flat pressable card'),
          ),
        ),
      ],
    );
  }
}
