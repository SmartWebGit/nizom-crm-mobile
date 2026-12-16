import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/files/file_pick_message.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// A picture in a form (course, cluster, cluster group, subgroup): the name of the picked file and
/// "Pick" / "Remove". Nothing picked means the record keeps the picture it has (or stays without
/// one), what [emptyText] says. The texts come from the caller, each form words them its own way.
class PickedImageField extends ConsumerWidget {
  const PickedImageField({
    super.key,
    required this.label,
    required this.emptyText,
    required this.pickText,
    required this.removeText,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String emptyText;
  final String pickText;
  final String removeText;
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
    final theme = Theme.of(context);
    final picked = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.s1h),
        Text(
          picked?.name ?? emptyText,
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
              label: pickText,
              icon: LucideIcons.image,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.small,
              expanded: false,
              onPressed: enabled ? () => _pick(context, ref) : null,
            ),
            if (picked != null) ...[
              const SizedBox(width: AppSpacing.s2),
              AppButton(
                label: removeText,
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
