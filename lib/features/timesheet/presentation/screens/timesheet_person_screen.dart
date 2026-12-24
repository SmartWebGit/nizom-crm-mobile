import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_person_body.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// One person of the month's timesheet; the month is the one picked on the list.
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
                return person == null
                    ? EmptyState(message: l10n.timesheetPersonMissing)
                    : TimesheetPersonBody(month: data, person: person);
              },
            ),
          ],
        ),
      ),
    );
  }
}
