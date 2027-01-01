import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_confirm_answers.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// What a confirmation is about: sets the icon tile and the color of the main button.
/// Asks "are you sure?" and returns whether the user confirmed (DESIGN.md, "showConfirmDialog"):
/// a white window (radius 20), an icon tile with an edge in the color of [tone], an 18/800 title,
/// calm text, and two equal buttons — "Cancel" (grey) and the action (red for [AppTone.error]).
/// It pops in from 0.92 with a slight overshoot; a tap outside answers `false`.
///
/// [danger] is the short form of `tone: AppTone.error`. [AppTone.neutral] looks like info.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  bool danger = false,
  AppTone? tone,
  String? cancelLabel,
}) async {
  final effectiveTone = tone ?? (danger ? AppTone.error : AppTone.info);
  final reduced = AppMotion.reduced(context);
  unawaited(AppHaptics.press());
  final result = await AppSounds.around(
    showGeneralDialog<bool>(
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
      transitionBuilder: (context, animation, _, child) {
        if (reduced || AppMotion.reduced(context)) return child;
        return DualTransitionBuilder(
          animation: animation,
          forwardBuilder: (context, anim, child) => FadeTransition(
            opacity: _dialogEnterFade.animate(anim),
            child: ScaleTransition(
              scale: _dialogEnterScale.animate(anim),
              child: child,
            ),
          ),
          reverseBuilder: (context, anim, child) => FadeTransition(
            opacity: _dialogExitFade.animate(anim),
            child: ScaleTransition(
              scale: _dialogExitScale.animate(anim),
              child: child,
            ),
          ),
          child: RepaintBoundary(child: child),
        );
      },
    ),
  );
  return result ?? false;
}

final Animatable<double> _dialogEnterFade = CurveTween(
  curve: const Interval(0.0, 0.72, curve: AppMotion.enter),
);

final Animatable<double> _dialogEnterScale = Tween<double>(
  begin: AppMotion.popFrom,
  end: 1.0,
).chain(CurveTween(curve: AppMotion.popCurve));

final Animatable<double> _dialogExitFade = Tween<double>(
  begin: 1.0,
  end: 0.0,
).chain(CurveTween(curve: const Interval(0.0, 0.74, curve: AppMotion.enter)));

final Animatable<double> _dialogExitScale = Tween<double>(
  begin: 1.0,
  end: AppMotion.popFrom,
).chain(CurveTween(curve: const Interval(0.0, 0.74, curve: AppMotion.enter)));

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
  final AppTone tone;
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
      AppTone.error => (
        LucideIcons.triangleAlert,
        colors.errorFill,
        colors.errorEdge,
        colors.onSuccess,
        AppButtonVariant.danger,
      ),
      AppTone.warning => (
        LucideIcons.circleAlert,
        colors.warningFill,
        colors.warningEdge,
        colors.onWarning,
        AppButtonVariant.warning,
      ),
      AppTone.success => (
        LucideIcons.check,
        colors.successFill,
        colors.successEdge,
        colors.onSuccess,
        AppButtonVariant.success,
      ),
      AppTone.info || AppTone.neutral => (
        LucideIcons.info,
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
            AppConfirmAnswers(
              cancel: AppButton(
                label: cancelLabel,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                onPressed: () => onAnswer(false),
              ),
              confirm: AppButton(
                label: confirmLabel,
                variant: variant,
                size: AppButtonSize.medium,
                onPressed: () => onAnswer(true),
              ),
              longest: confirmLabel.length > cancelLabel.length
                  ? confirmLabel
                  : cancelLabel,
            ),
          ],
        ),
      ),
    );
  }
}
