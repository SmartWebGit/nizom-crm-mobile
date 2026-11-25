import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// What a confirmation is about: sets the icon tile and the color of the main button.
enum ConfirmTone { danger, warning, success, info }

/// Asks "are you sure?" and returns whether the user confirmed (DESIGN.md, "showConfirmDialog"):
/// a white window (radius 20), an icon tile with an edge in the color of [tone], an 18/800 title,
/// calm text, and two equal buttons — "Cancel" (grey) and the action (red for [ConfirmTone.danger]).
/// It pops in from 0.92 with a slight overshoot; a tap outside answers `false`.
///
/// [danger] is the short form of `tone: ConfirmTone.danger`.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  bool danger = false,
  ConfirmTone? tone,
  String? cancelLabel,
}) async {
  final effectiveTone =
      tone ?? (danger ? ConfirmTone.danger : ConfirmTone.info);
  final reduced = AppMotion.reduced(context);
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Theme.of(context).colorScheme.scrim,
    transitionDuration: reduced ? Duration.zero : AppMotion.pop,
    pageBuilder: (dialogContext, _, _) => AppConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel ?? dialogContext.l10n.cancel,
      tone: effectiveTone,
      onAnswer: (answer) => Navigator.of(dialogContext).pop(answer),
    ),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: AppMotion.curve),
      child: ScaleTransition(
        scale: Tween(begin: AppMotion.popFrom, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: AppMotion.popCurve,
            reverseCurve: AppMotion.exitCurve,
          ),
        ),
        child: child,
      ),
    ),
  );
  return result ?? false;
}

/// The window of [showConfirmDialog]; public for tests and for the UI-kit screen.
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.tone,
    required this.onAnswer,
  });

  final String title;
  final String? message;
  final String confirmLabel;
  final String cancelLabel;
  final ConfirmTone tone;
  final ValueChanged<bool> onAnswer;

  static const double _iconTile = 52;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (
      IconData icon,
      Color face,
      Color edge,
      Color iconColor,
      AppButtonVariant variant,
    ) = switch (tone) {
      ConfirmTone.danger => (
        Icons.warning_amber_rounded,
        colors.errorFill,
        colors.errorEdge,
        colors.onSuccess,
        AppButtonVariant.danger,
      ),
      ConfirmTone.warning => (
        Icons.priority_high_rounded,
        colors.warningFill,
        colors.warningEdge,
        colors.onWarning,
        AppButtonVariant.primary,
      ),
      ConfirmTone.success => (
        Icons.check_rounded,
        colors.successFill,
        colors.successEdge,
        colors.onSuccess,
        AppButtonVariant.success,
      ),
      ConfirmTone.info => (
        Icons.info_outline_rounded,
        colors.primaryFill,
        colors.primaryEdge,
        colors.onSuccess,
        AppButtonVariant.primary,
      ),
    };

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4h,
        vertical: AppSpacing.s5,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EdgePressable(
              onTap: null,
              face: face,
              edge: edge,
              borderRadius: AppRadius.lgBorder,
              edgeHeight: AppSizes.edge,
              semanticsButton: false,
              child: SizedBox.square(
                dimension: _iconTile,
                child: Icon(icon, color: iconColor, size: 28),
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(color: scheme.onSurface),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.s1h),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s4),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: cancelLabel,
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.medium,
                    onPressed: () => onAnswer(false),
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: AppButton(
                    label: confirmLabel,
                    variant: variant,
                    size: AppButtonSize.medium,
                    onPressed: () => onAnswer(true),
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
