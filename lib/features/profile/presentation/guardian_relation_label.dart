import 'package:nizom_crm_mobile/core/enums/guardian_relation.dart';
import 'package:nizom_crm_mobile/core/enums/guardian_relation_label.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Who the guardian is to the student, from the backend's relation name (`Mother`, `Father`,
/// ...); anything else is "Other".
String guardianRelationLabel(AppLocalizations l10n, String relation) =>
    GuardianRelation.fromName(relation).label(l10n);
