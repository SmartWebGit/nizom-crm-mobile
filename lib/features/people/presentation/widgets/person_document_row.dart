import 'dart:typed_data';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/people/domain/document_kind.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:share_plus/share_plus.dart';

/// The document on a person's card (a teacher's, an employee's, a student's): "Open" downloads the
/// file and hands it to the phone's share sheet (a viewer, a chat, the files). Without a file the
/// row says so and, for those who may, offers to upload one.
class PersonDocumentRow extends StatefulWidget {
  const PersonDocumentRow({
    super.key,
    required this.personId,
    required this.path,
    required this.load,
    this.onUpload,
    this.uploadLocked = false,
    this.framed = true,
  });

  /// Names the shared file: `document_7.pdf`.
  final int personId;

  /// Where the server keeps the file; `null` — none was uploaded.
  final String? path;
  final Future<Uint8List> Function() load;

  /// `null` for those who may not upload.
  final VoidCallback? onUpload;

  /// The branch's subscription is paused: "Upload" wears the lock. A stored file still opens.
  final bool uploadLocked;

  /// `false` where the surface is already a card (the panel under folder tabs).
  final bool framed;

  @override
  State<PersonDocumentRow> createState() => _PersonDocumentRowState();
}

class _PersonDocumentRowState extends State<PersonDocumentRow> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    final l10n = context.l10n;
    // Read before the await: the toast still shows if the screen is left meanwhile.
    final messenger = ScaffoldMessenger.of(context);
    final name = 'document_${widget.personId}';
    final path = widget.path;
    setState(() => _opening = true);
    try {
      final bytes = await widget.load();
      if (!mounted) return;
      final kind = documentKind(bytes, path: path);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: kind.mime)],
          fileNameOverrides: ['$name.${kind.extension}'],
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
    final has = widget.path != null;
    final type = documentExtension(widget.path);
    final upload = widget.onUpload;
    final row = Row(
      children: [
        const ProfileIconTile(icon: LucideIcons.fileText),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.mentorDocument, style: theme.textTheme.titleSmall),
              Text(
                !has
                    ? l10n.mentorDocumentNone
                    : type?.toUpperCase() ?? l10n.mentorDocumentUploaded,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (has || upload != null) ...[
          const SizedBox(width: AppSpacing.s2),
          AppButton(
            label: has ? l10n.actionOpen : l10n.photoUpload,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.small,
            expanded: false,
            loading: _opening,
            locked: !has && widget.uploadLocked,
            onPressed: has ? _open : upload,
          ),
        ],
      ],
    );
    return widget.framed
        ? AppCard(padding: const EdgeInsets.all(AppSpacing.s3), child: row)
        : row;
  }
}
