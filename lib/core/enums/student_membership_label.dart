import 'package:nizom_crm_mobile/core/enums/student_membership.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Text of a student's place in a group. A new state is added here and nowhere else.
extension StudentMembershipLabel on StudentMembership {
  String label(AppLocalizations l10n) => switch (this) {
    StudentMembership.studying => l10n.membershipStudying,
    StudentMembership.left => l10n.membershipLeft,
    StudentMembership.removed => l10n.membershipRemoved,
    StudentMembership.transferred => l10n.membershipTransferred,
  };
}
