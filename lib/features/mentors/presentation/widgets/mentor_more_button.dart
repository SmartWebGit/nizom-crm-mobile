import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_actions.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_form_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/update_profile_picture_sheet.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/files/file_pick_message.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

enum _MentorAction { edit, photo, document, delete, history }

/// The "⋯" of a teacher's card: edit, change the photo, upload the document and delete. Only for
/// those who may, and not while the branch's subscription is paused (then the button says why).
class MentorMoreButton extends ConsumerWidget {
  const MentorMoreButton({super.key, required this.mentor});

  final MentorProfile mentor;

  /// Whether the signed-in person gets the button at all.
  static bool visibleFor(WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    return can(role, AppAction.mentorsEdit) ||
        can(role, AppAction.mentorsDelete);
  }

  /// Mentors being deleted: the menu stays shut until the server answers.
  static final _deleting = <int>{};

  /// Mentors whose document is on its way.
  static final _uploading = <int>{};

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (_deleting.contains(mentor.id)) return;
    final l10n = context.l10n;
    final role = ref.read(currentRoleProvider);
    final readOnly = ref.read(isReadOnlyProvider);
    final history = canViewAuditHistory(role);
    // A paused subscription shuts every change, but the history is only read.
    if (readOnly && !history) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    final action = await showAppMenu<_MentorAction>(
      context,
      items: [
        if (!readOnly && can(role, AppAction.mentorsEdit)) ...[
          AppMenuItem(
            value: _MentorAction.edit,
            label: l10n.mentorEditAction,
            icon: LucideIcons.pencil,
          ),
          AppMenuItem(
            value: _MentorAction.photo,
            label: l10n.mentorPhotoAction,
            icon: LucideIcons.camera,
          ),
          AppMenuItem(
            value: _MentorAction.document,
            label: l10n.mentorDocumentUpload,
            icon: LucideIcons.fileUp,
          ),
        ],
        if (history) auditHistoryMenuItem(l10n, _MentorAction.history),
        if (!readOnly && can(role, AppAction.mentorsDelete))
          AppMenuItem(
            value: _MentorAction.delete,
            label: l10n.mentorDeleteAction,
            icon: LucideIcons.trash2,
            danger: true,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _MentorAction.history:
        await AuditHistorySheet.show(
          context,
          entityType: 'Mentor',
          entityId: mentor.id,
          title: mentor.fullName,
        );
      case _MentorAction.edit:
        await MentorFormSheet.edit(context, mentor);
      case _MentorAction.photo:
        await _upload(
          context,
          ref,
          title: null,
          saved: l10n.studentPhotoSaved,
          send: ref.read(mentorActionsProvider).updatePhoto,
        );
      case _MentorAction.document:
        await _uploadDocument(context, ref);
      case _MentorAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _upload(
    BuildContext context,
    WidgetRef ref, {
    required String? title,
    required String saved,
    required Future<void> Function(int id, List<int> bytes, String fileName)
    send,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final updated = await UpdateProfilePictureSheet.show(
      context,
      currentImageUrl: title == null ? mentor.imageUrl : null,
      userName: mentor.fullName,
      title: title,
      upload: (bytes, fileName) => send(mentor.id, bytes, fileName),
    );
    if (updated) messenger.showSuccess(saved);
  }

  /// The teacher's document (pdf, doc, docx or a picture, up to 50 MB) from the phone's files; it
  /// goes to the server at once and the old file is replaced.
  Future<void> _uploadDocument(BuildContext context, WidgetRef ref) async {
    if (!_uploading.add(mentor.id)) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(mentorActionsProvider);
    final picker = ref.read(appFilePickerProvider);
    try {
      final file = await picker.pick(
        extensions: AppFilePicker.documentExtensions,
        maxMegabytes: AppFilePicker.documentMaxMegabytes,
      );
      if (file == null) return;
      messenger.showInfo(l10n.mentorDocumentUploading);
      await actions.updateDocument(mentor.id, file.bytes, file.name);
      messenger.showSuccess(l10n.mentorDocumentSaved);
    } on FilePickException catch (error) {
      messenger.showWarning(filePickMessage(l10n, error));
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.mentorDocumentError),
      );
    } finally {
      _uploading.remove(mentor.id);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.mentorDeleteConfirm,
      message: l10n.mentorDeleteMessage(mentor.fullName),
      confirmLabel: l10n.mentorDeleteAction,
      danger: true,
    );
    if (!confirmed || !context.mounted || !_deleting.add(mentor.id)) return;
    try {
      await ref.read(mentorActionsProvider).delete(mentor.id);
      messenger.showSuccess(l10n.mentorDeleted, event: ToastEvent.removed);
      if (navigator.canPop()) navigator.pop();
    } on Object catch (error) {
      // The server names the groups that still need another mentor, in its own words.
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.mentorDeleteError),
      );
    } finally {
      _deleting.remove(mentor.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.screenH),
      child: Builder(
        // The menu hangs from the button itself, so it needs the button's own context.
        builder: (buttonContext) => AppIconButton(
          icon: LucideIcons.ellipsis,
          tooltip: context.l10n.mentorMoreActions,
          onPressed: () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}
