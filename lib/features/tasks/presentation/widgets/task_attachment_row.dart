import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/people/domain/document_kind.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_attachment.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/task_actions.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/task_access.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:share_plus/share_plus.dart';

/// One file under a task: tap downloads it and hands it to the phone's share sheet (a viewer, a
/// chat, the files); the bin deletes it for whoever uploaded it and for the reviewers.
class TaskAttachmentRow extends ConsumerStatefulWidget {
  const TaskAttachmentRow({
    super.key,
    required this.taskId,
    required this.attachment,
    this.canDelete = true,
  });

  final int taskId;
  final TaskAttachment attachment;
  final bool canDelete;

  /// The type for the share sheet: the server's own word, else by the first bytes (an old file
  /// without it). Never by the bytes first: a spreadsheet is a zip like a Word file.
  static String shareMime(TaskAttachment attachment, Uint8List bytes) =>
      attachment.contentType ?? documentKind(bytes).mime;

  /// "340 KB", "2.4 MB": a file's size for the second line.
  static String sizeLabel(AppLocalizations l10n, int bytes) {
    const megabyte = 1024 * 1024;
    if (bytes >= megabyte) {
      return l10n.tasksFileSizeMb((bytes / megabyte).toStringAsFixed(1));
    }
    return l10n.tasksFileSizeKb(((bytes + 1023) ~/ 1024).toString());
  }

  @override
  ConsumerState<TaskAttachmentRow> createState() => _TaskAttachmentRowState();
}

class _TaskAttachmentRowState extends ConsumerState<TaskAttachmentRow> {
  /// Separate flags so downloading does not turn the delete icon into a spinner.
  bool _opening = false;
  bool _deleting = false;
  bool get _busy => _opening || _deleting;

  Future<void> _open() async {
    final attachmentId = widget.attachment.id;
    if (_busy || attachmentId <= 0) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(taskActionsProvider);
    final name = widget.attachment.name;
    setState(() => _opening = true);
    try {
      final bytes = await actions.download(widget.taskId, attachmentId);
      if (!mounted) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: TaskAttachmentRow.shareMime(widget.attachment, bytes),
            ),
          ],
          fileNameOverrides: [name],
        ),
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.tasksAttachmentOpenError),
      );
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _delete() async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(taskActionsProvider);
    final attachment = widget.attachment;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.tasksAttachmentDelete,
      message: l10n.tasksAttachmentDeleteMessage(attachment.name),
      confirmLabel: l10n.tasksAttachmentDelete,
      danger: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting = true);
    try {
      await actions.deleteAttachment(widget.taskId, attachment.id);
      messenger.showSuccess(
        l10n.tasksAttachmentDeleted,
        event: ToastEvent.removed,
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(
          l10n,
          error,
          fallback: l10n.tasksAttachmentDeleteError,
        ),
      );
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final attachment = widget.attachment;
    final user = ref.watch(currentUserProvider);
    final mayDelete =
        widget.canDelete &&
        (isTaskReviewer(user?.role) ||
            (attachment.uploaderId != null &&
                attachment.uploaderId == int.tryParse(user?.id ?? '')));
    final size = attachment.sizeBytes;
    final subtitle = [
      if (size != null && size > 0) TaskAttachmentRow.sizeLabel(l10n, size),
      ?attachment.uploaderName,
      formatDateTime(attachment.createdAt),
    ].where((part) => part.isNotEmpty).join(' · ');

    return AppTile(
      title: attachment.name,
      subtitle: subtitle.isEmpty ? null : subtitle,
      leading: AppIconSquare(
        icon: LucideIcons.paperclip,
        background: colors.primarySoft,
        foreground: colors.primaryText,
      ),
      trailing: mayDelete
          ? AppIconButton(
              icon: LucideIcons.trash2,
              tooltip: l10n.tasksAttachmentDelete,
              variant: AppIconButtonVariant.secondary,
              loading: _deleting,
              onPressed: ref.watch(isReadOnlyProvider) || _busy
                  ? null
                  : _delete,
            )
          : null,
      onTap: attachment.id <= 0 || _busy ? null : _open,
    );
  }
}
