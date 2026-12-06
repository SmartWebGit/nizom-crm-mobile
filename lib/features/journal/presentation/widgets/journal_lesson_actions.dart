import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "+ Extra lesson" and "Cancel the lesson", one under the other: two long phrases do not fit side
/// by side on a phone without being cut. A button without its callback is not shown.
class JournalLessonActions extends StatelessWidget {
  const JournalLessonActions({
    super.key,
    this.onAddLesson,
    this.onCancelLesson,
  });

  final VoidCallback? onAddLesson;
  final VoidCallback? onCancelLesson;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onAddLesson = this.onAddLesson;
    final onCancelLesson = this.onCancelLesson;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onAddLesson != null)
          AppButton(
            label: l10n.journalAddLessonButton,
            icon: LucideIcons.plus,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            onPressed: onAddLesson,
          ),
        if (onAddLesson != null && onCancelLesson != null)
          const SizedBox(height: AppSpacing.s2),
        if (onCancelLesson != null)
          AppButton(
            label: l10n.journalCancelLessonButton,
            icon: LucideIcons.trash2,
            variant: AppButtonVariant.dangerOutline,
            size: AppButtonSize.medium,
            onPressed: onCancelLesson,
          ),
      ],
    );
  }
}
