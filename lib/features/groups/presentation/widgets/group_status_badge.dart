import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Badge for a group status; nothing for a status the app does not know.
class GroupStatusBadge extends StatelessWidget {
  const GroupStatusBadge({super.key, required this.status});

  final GroupStatus? status;

  @override
  Widget build(BuildContext context) {
    final value = status;
    if (value == null) return const SizedBox.shrink();
    return StatusBadge(label: value.groupLabel(context.l10n), tone: value.tone);
  }
}
