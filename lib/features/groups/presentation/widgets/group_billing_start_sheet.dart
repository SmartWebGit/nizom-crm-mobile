import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/groups/domain/billing_start_subject.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_actions.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/billing_start_sheet.dart';

/// "Payment start date" of a course group: [BillingStartSheet] with the group's dates.
abstract final class GroupBillingStartSheet {
  static Future<void> show(BuildContext context, Group group) =>
      BillingStartSheet.show(
        context,
        subject: BillingStartSubject(
          startDate: group.startDate,
          billingStartDate: group.billingStartDate,
          started: group.started,
          durationMonth: group.durationMonth,
        ),
        save: (ref, date, months) => ref
            .read(groupActionsProvider)
            .setBillingStart(group.id, date, months: months),
      );
}
