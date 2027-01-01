import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// The panel at the bottom while lessons are being picked: "Mark held · N" for the picked ones,
/// all or none (a lesson the server refuses keeps them all unmarked, and the toast says why).
/// Draws nothing outside picking.
class UnmarkedMarkBar extends ConsumerStatefulWidget {
  const UnmarkedMarkBar({super.key});

  @override
  ConsumerState<UnmarkedMarkBar> createState() => _UnmarkedMarkBarState();
}

class _UnmarkedMarkBarState extends ConsumerState<UnmarkedMarkBar> {
  bool _busy = false;

  Future<void> _mark(List<int> lessonIds) async {
    if (_busy || lessonIds.isEmpty) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(unmarkedActionsProvider).markHeld(lessonIds);
      if (mounted) ref.read(unmarkedSelectionProvider.notifier).stop();
      messenger.showSuccess(
        l10n.unmarkedMarked(lessonIds.length),
        event: ToastEvent.lessonDone,
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.unmarkedMarkError),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final picked = ref.watch(unmarkedSelectionProvider);
    if (picked == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final overLimit = picked.length > UnmarkedActions.maxBatch;
    final ids = picked.take(UnmarkedActions.maxBatch).toList();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant, width: AppSizes.border),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenH,
            vertical: AppSpacing.s2h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (overLimit) ...[
                Text(
                  l10n.unmarkedLimitWarning(UnmarkedActions.maxBatch),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.appColors.warningText,
                  ),
                ),
                const SizedBox(height: AppSpacing.s1h),
              ],
              AppButton(
                label: ids.isEmpty
                    ? l10n.unmarkedPickHint
                    : l10n.unmarkedMarkHeld(ids.length),
                icon: LucideIcons.circleCheck,
                variant: AppButtonVariant.success,
                size: AppButtonSize.medium,
                loading: _busy,
                locked: ref.watch(isReadOnlyProvider),
                onPressed: ids.isEmpty || _busy ? null : () => _mark(ids),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
