import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The student's status ("Активен", "Неактивен", "Завершён") from `GET /api/Student/{id}`.
/// A small detail of the header: while it loads, or when it cannot be loaded, nothing is drawn.
class StudentCardStatusBadge extends ConsumerWidget {
  const StudentCardStatusBadge({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref
        .watch(studentDetailProvider(studentId))
        .value
        ?.activeStatus;
    if (status == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s1),
      child: StatusBadge(label: status.label(context.l10n), tone: status.tone),
    );
  }
}
