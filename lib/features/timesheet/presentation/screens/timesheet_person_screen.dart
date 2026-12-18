import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_day_tile.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_mark_sheet.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_schedule_card.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_schedule_sheet.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_summary_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// One person of the month's timesheet: the numbers, the schedule (employee), the marked days and
/// the button that marks more. A teacher's days come from the journal and are only shown.
class TimesheetPersonScreen extends ConsumerWidget {
  const TimesheetPersonScreen({
    super.key,
    required this.isMentor,
    required this.personId,
  });

  final bool isMentor;
  final int personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final month = ref.watch(reportMonthProvider);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final sheet = ref.watch(timesheetProvider);
    final person = sheet.value?.person(mentor: isMentor, id: personId);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(person?.fullName ?? l10n.timesheetTitle),
      ),
      body: AppRefresh(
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
            AsyncValueView<TimesheetMonth>(
              value: sheet,
              onRetry: () => ref.invalidate(timesheetProvider),
              loading: const SkeletonTileList(),
              data: (data) {
                final person = data.person(mentor: isMentor, id: personId);
                if (person == null) {
                  return EmptyState(message: l10n.timesheetPersonMissing);
                }
                final locked = data.isConfirmed || person.isPayrollLocked;
                final hint = person.isMentor
                    ? l10n.timesheetMentorHint
                    : data.isConfirmed
                    ? l10n.timesheetConfirmedLockHint
                    : person.isPayrollLocked
                    ? l10n.timesheetLockedHint
                    : null;
                final theme = Theme.of(context);
                const gap = SizedBox(height: AppSpacing.s2);
                const sectionGap = SizedBox(height: AppSpacing.s4);
                final days = person.notable;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TimesheetSummaryCard(person: person),
                    if (hint != null) ...[
                      gap,
                      Text(
                        hint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (!person.isMentor) ...[
                      sectionGap,
                      TimesheetScheduleCard(
                        person: person,
                        // A schedule from a later month is allowed in a checked month: the
                        // server refuses (409) only for an approved salary.
                        onEdit: isReadOnly
                            ? null
                            : () =>
                                  TimesheetScheduleSheet.show(context, person),
                      ),
                      sectionGap,
                      AppButton(
                        label: l10n.timesheetMarkAction,
                        icon: LucideIcons.calendarCheck,
                        locked: isReadOnly,
                        onPressed: locked
                            ? null
                            : () => TimesheetMarkSheet.show(
                                context,
                                person: person,
                                year: month.year,
                                month: month.month,
                              ),
                      ),
                    ],
                    sectionGap,
                    SectionDivider(
                      label: person.isMentor
                          ? l10n.timesheetDaysMentorTitle
                          : l10n.timesheetDaysTitle,
                    ),
                    gap,
                    if (days.isEmpty)
                      Text(
                        person.isMentor
                            ? l10n.timesheetDaysMentorEmpty
                            : l10n.timesheetDaysEmpty,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    for (final day in days) ...[
                      TimesheetDayTile(
                        day: day,
                        isMentor: person.isMentor,
                        onTap: person.isMentor || locked || isReadOnly
                            ? null
                            : () => TimesheetMarkSheet.show(
                                context,
                                person: person,
                                year: month.year,
                                month: month.month,
                                day: day.date,
                              ),
                      ),
                      gap,
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
