import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';

/// Start and end date of the group, and its description when it has one.
class GroupPeriodCard extends StatelessWidget {
  const GroupPeriodCard({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final description = group.description;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InfoItem(
                  label: l10n.groupStartDate,
                  value: formatDate(group.startDate),
                ),
              ),
              Expanded(
                child: InfoItem(
                  label: l10n.groupEndDate,
                  value: formatDate(group.endDate),
                ),
              ),
            ],
          ),
          if (description != null) ...[
            const SizedBox(height: AppSpacing.s4),
            InfoItem(label: l10n.groupDescription, value: description),
          ],
        ],
      ),
    );
  }
}
