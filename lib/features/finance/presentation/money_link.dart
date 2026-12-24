import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show IconData;
import 'package:nizom_crm_mobile/core/navigation/app_routes.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Where a line about money leads: the card of its student, mentor or employee, its group.
class MoneyLink {
  const MoneyLink({
    required this.icon,
    required this.title,
    required this.path,
    this.caption,
  });

  /// The card of a person; without a [name] the row is called by the card it opens. [caption]:
  /// other words under the name than what the card is.
  factory MoneyLink.person(
    AppLocalizations l10n,
    CashRecipientType type, {
    required int id,
    required String? name,
    String? caption,
  }) {
    final (icon, card, path) = switch (type) {
      CashRecipientType.student => (
        LucideIcons.user,
        l10n.cashOpenStudent,
        AppRoutes.studentCard(id),
      ),
      CashRecipientType.mentor => (
        LucideIcons.presentation,
        l10n.salaryRowMentorCard,
        AppRoutes.mentorCard(id),
      ),
      CashRecipientType.employee => (
        LucideIcons.briefcaseBusiness,
        l10n.salaryRowEmployeeCard,
        AppRoutes.employeeCard(id),
      ),
    };
    return MoneyLink(
      icon: icon,
      title: name ?? card,
      caption: caption ?? (name == null ? null : card),
      path: path,
    );
  }

  /// A course group or, for [isCluster], a cluster group (a cohort): two ids for the server.
  /// [caption]: other words under the name than what the group is.
  factory MoneyLink.group(
    AppLocalizations l10n, {
    required int id,
    required bool isCluster,
    required String? name,
    String? caption,
  }) {
    final kind = isCluster ? l10n.moneyLinkCohort : l10n.filterGroup;
    return MoneyLink(
      icon: isCluster ? LucideIcons.layers : LucideIcons.users,
      title: name ?? kind,
      caption: caption ?? (name == null ? null : kind),
      path: isCluster ? AppRoutes.cohort(id) : '${AppRoutes.groups}/$id',
    );
  }

  /// The group of a line that names it by one of two ids; `null` when it has neither.
  static MoneyLink? groupOf(
    AppLocalizations l10n, {
    required int? groupId,
    required int? clusterGroupId,
    required String? name,
  }) {
    final id = clusterGroupId ?? groupId;
    return id == null
        ? null
        : MoneyLink.group(
            l10n,
            id: id,
            isCluster: clusterGroupId != null,
            name: name,
          );
  }

  final IconData icon;
  final String title;
  final String? caption;
  final String path;
}
