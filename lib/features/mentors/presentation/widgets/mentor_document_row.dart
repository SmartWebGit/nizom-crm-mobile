import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/document_kind.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_actions.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:share_plus/share_plus.dart';

/// The teacher's document: "Open" downloads the file and hands it to the phone's share sheet (to a
/// viewer, a chat, the files); without a file the row says so.
class MentorDocumentRow extends ConsumerStatefulWidget {
  const MentorDocumentRow({super.key, required this.mentor});

  final MentorProfile mentor;

  @override
  ConsumerState<MentorDocumentRow> createState() => _MentorDocumentRowState();
}

class _MentorDocumentRowState extends ConsumerState<MentorDocumentRow> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    final l10n = context.l10n;
    // Read before the await: the toast still shows if the screen is left meanwhile.
    final messenger = ScaffoldMessenger.of(context);
    final id = widget.mentor.id;
    setState(() => _opening = true);
    try {
      final bytes = await ref.read(mentorActionsProvider).document(id);
      final kind = documentKind(bytes);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: kind.mime)],
          fileNameOverrides: ['document_$id.${kind.extension}'],
        ),
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.mentorDocumentOpenError),
      );
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final has = widget.mentor.hasDocument;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Row(
        children: [
          Icon(LucideIcons.fileText, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.mentorDocument, style: theme.textTheme.titleSmall),
                Text(
                  has ? l10n.mentorDocumentOpen : l10n.mentorDocumentNone,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (has)
            AppButton(
              label: l10n.mentorDocumentOpen,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.small,
              expanded: false,
              loading: _opening,
              onPressed: _open,
            ),
        ],
      ),
    );
  }
}
