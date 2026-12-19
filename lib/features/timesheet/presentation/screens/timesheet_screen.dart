import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_confirm_card.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_holidays_section.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_person_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Timesheet" of a month for the manager: is it checked, the holidays, and every person with worked
/// days out of planned. Only the exceptions to the schedule are marked (inside a person's card).
/// ‹ › step the months, the same stepper as the salary.
class TimesheetScreen extends ConsumerWidget {
  const TimesheetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    const sectionGap = SizedBox(height: AppSpacing.s4);
    const gap = SizedBox(height: AppSpacing.s2);
    final month = ref.watch(reportMonthProvider);
    final controller = ref.read(reportMonthProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.timesheetTitle),
        actions: [
          if (!ref.watch(timesheetNeedsBranchProvider) &&
              ref.watch(timesheetProvider).hasValue &&
              can(ref.watch(currentRoleProvider), AppAction.timesheetView))
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: ExcelShareButton(load: ref.read(exportTimesheetProvider)),
            ),
        ],
      ),
      body: ref.watch(timesheetNeedsBranchProvider)
          ? EmptyState(message: l10n.timesheetPickBranch)
          : AppRefresh(
              onRefresh: () async {
                ref.invalidate(timesheetProvider);
                try {
                  await ref.read(timesheetProvider.future);
                } on Object {
                  // The block shows its own error.
                }
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: context.screenPadding,
                children: [
                  AppPeriodStepper.month(
                    value: month,
                    onChanged: controller.pick,
                  ),
                  sectionGap,
                  AsyncValueView<TimesheetMonth>(
                    value: ref.watch(timesheetProvider),
                    onRetry: () => ref.invalidate(timesheetProvider),
                    loading: const SkeletonTileList(itemCount: 4),
                    data: (sheet) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TimesheetConfirmCard(month: sheet),
                        sectionGap,
                        TimesheetHolidaysSection(month: sheet),
                        sectionGap,
                        SectionDivider(label: l10n.timesheetPeopleTitle),
                        gap,
                        if (sheet.people.isEmpty)
                          EmptyState(message: l10n.timesheetPeopleEmpty),
                        for (final person in sheet.people) ...[
                          TimesheetPersonTile(
                            person: person,
                            onTap: () => context.push(
                              AppRoutes.timesheetPerson(
                                mentor: person.isMentor,
                                id: person.id,
                              ),
                            ),
                          ),
                          gap,
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
