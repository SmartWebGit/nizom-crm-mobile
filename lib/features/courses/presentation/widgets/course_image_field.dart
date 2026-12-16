import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/files/file_pick_message.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// The course picture in the course form: the name of the picked file and "Pick" / "Remove".
/// Nothing picked means the course keeps the picture it has (or stays without one).
class CourseImageField extends ConsumerWidget {
  const CourseImageField({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final PickedFile? value;
  final ValueChanged<PickedFile?> onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await ref
          .read(appFilePickerProvider)
          .pick(
            extensions: AppFilePicker.imageExtensions,
            maxMegabytes: AppFilePicker.imageMaxMegabytes,
          );
      if (file != null && context.mounted) onChanged(file);
    } on FilePickException catch (error) {
      messenger.showWarning(filePickMessage(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final picked = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.courseImageLabel, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.s1h),
        Text(
          picked?.name ?? l10n.courseImageNone,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        Row(
          children: [
            AppButton(
              label: l10n.courseImagePick,
              icon: LucideIcons.image,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.small,
              expanded: false,
              onPressed: enabled ? () => _pick(context, ref) : null,
            ),
            if (picked != null) ...[
              const SizedBox(width: AppSpacing.s2),
              AppButton(
                label: l10n.courseImageRemove,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                expanded: false,
                onPressed: enabled ? () => onChanged(null) : null,
              ),
            ],
          ],
        ),
      ],
    );
  }
}
