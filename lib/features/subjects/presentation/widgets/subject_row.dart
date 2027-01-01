import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/subjects/domain/subject.dart';
import 'package:nizom_crm_mobile/features/subjects/presentation/providers/subjects_providers.dart';
import 'package:nizom_crm_mobile/features/subjects/presentation/widgets/subject_form_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

enum _SubjectAction { rename, delete }

/// One subject of the branch. A tap opens its menu: rename (not for a SuperAdmin, the server
/// refuses) and delete. A subject in use is not deleted: the server says so and the toast repeats
/// it.
class SubjectRow extends ConsumerWidget {
  const SubjectRow({super.key, required this.subject});

  final Subject subject;

  /// Subjects being deleted: the menu stays shut until the server answers.
  static final _deleting = <int>{};

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (_deleting.contains(subject.id)) return;
    final l10n = context.l10n;
    if (ref.read(isReadOnlyProvider)) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    final action = await showAppMenu<_SubjectAction>(
      context,
      items: [
        if (ref.read(mayEditSubjectsProvider))
          AppMenuItem(
            value: _SubjectAction.rename,
            label: l10n.subjectsRenameTitle,
            icon: LucideIcons.pencil,
          ),
        AppMenuItem(
          value: _SubjectAction.delete,
          label: l10n.subjectsDeleteAction,
          icon: LucideIcons.trash2,
          danger: true,
        ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _SubjectAction.rename:
        await SubjectFormSheet.rename(context, subject);
      case _SubjectAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.subjectsDeleteConfirm,
      message: l10n.subjectsDeleteMessage(subject.name),
      confirmLabel: l10n.subjectsDeleteAction,
      danger: true,
    );
    if (!confirmed || !context.mounted || !_deleting.add(subject.id)) return;
    try {
      await ref.read(subjectActionsProvider).delete(subject.id);
      messenger.showSuccess(l10n.subjectsDeleted, event: ToastEvent.removed);
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.subjectsDeleteError),
      );
    } finally {
      _deleting.remove(subject.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mayChange = can(
      ref.watch(currentRoleProvider),
      AppAction.settingsSubjectsView,
    );
    return AppTile(
      title: subject.name,
      showChevron: false,
      trailing: mayChange ? const Icon(LucideIcons.ellipsisVertical) : null,
      onTap: mayChange ? () => _open(context, ref) : null,
    );
  }
}
