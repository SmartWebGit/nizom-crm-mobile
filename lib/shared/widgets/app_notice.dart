import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// A soft plate that explains what is on the screen next to it: [title] in bold, [message] under it
/// and, when something can be done about it, a small button. The phone's version of the web's
/// `InfoNotice` and of its amber strips ("no new lesson dates").
///
/// It is not for a refused form ([AppErrorPlate] is) and not for a short "done" (a toast).
class AppNotice extends StatelessWidget {
  const AppNotice({
    super.key,
    this.title,
    this.message,
    this.icon = LucideIcons.info,
    this.tone = AppTone.info,
    this.actionLabel,
    this.onAction,
    this.actionLocked = false,
  }) : assert(title != null || message != null, 'Nothing to say');

  final String? title;
  final String? message;
  final IconData icon;
  final AppTone tone;

  /// The button under the text; shown when both the label and [onAction] are there.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The branch's subscription is paused: the button stays, with a lock.
  final bool actionLocked;

  @override
  Widget build(BuildContext context) {
    final soft = context.appColors.soft(tone);
    final textTheme = Theme.of(context).textTheme;
    final action = actionLabel;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: soft.background,
        borderRadius: AppRadius.mdBorder,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: soft.foreground),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title case final title?)
                  Text(
                    title,
                    style: textTheme.bodyMedium?.copyWith(
                      color: soft.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (message case final message?)
                  Text(
                    message,
                    style: textTheme.bodySmall?.copyWith(
                      color: soft.foreground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                if (action != null && onAction != null) ...[
                  const SizedBox(height: AppSpacing.s2),
                  AppButton(
                    label: action,
                    size: AppButtonSize.small,
                    expanded: false,
                    locked: actionLocked,
                    onPressed: onAction,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
