import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/groups/domain/billing_start_subject.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/billing_start_sheet.dart';

/// "Payment start date" of a cluster group: [BillingStartSheet] with its dates. It moves the
/// payment periods of all its students (`nizom-docs/api/clusters.md` §14.1).
abstract final class CohortBillingStartSheet {
  static Future<void> show(BuildContext context, ClusterGroup cohort) =>
      BillingStartSheet.show(
        context,
        subject: BillingStartSubject(
          startDate: cohort.startDate,
          billingStartDate: cohort.billingStartDate,
          started: cohort.started,
          durationMonth: cohort.durationMonth,
        ),
        save: (ref, date, months) => ref
            .read(cohortActionsProvider)
            .setBillingStart(cohort, date, months: months),
      );
}
