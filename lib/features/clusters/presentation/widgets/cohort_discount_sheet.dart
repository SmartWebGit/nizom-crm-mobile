import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_discount_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// The student's discount in a cluster group (`discounts.md`): so many somoni off each month, for
/// the whole package of subjects. The sheet first asks the server which discount is in force, then
/// shows the form with that amount; "Remove" takes it off.
class CohortDiscountSheet extends ConsumerWidget {
  const CohortDiscountSheet({
    super.key,
    required this.cohortId,
    required this.student,
  });

  final int cohortId;
  final CohortStudent student;

  static Future<void> show(
    BuildContext context, {
    required int cohortId,
    required CohortStudent student,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => CohortDiscountSheet(cohortId: cohortId, student: student),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = cohortDiscountProvider((cohortId, student.studentId));

    return AppSheetFrame(
      title: context.l10n.groupStudentDiscount,
      subtitle: student.studentName,
      child: AsyncValueView(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        loading: const SkeletonBox(height: 120),
        data: (current) => CohortDiscountForm(
          cohortId: cohortId,
          studentId: student.studentId,
          current: current,
        ),
      ),
    );
  }
}
