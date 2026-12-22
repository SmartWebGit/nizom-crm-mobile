import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/groups/data/group_extras_repository.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Why the server did not save the group form, in the person's language.
String groupFormError(
  AppLocalizations l10n,
  Object error, {
  required bool isNew,
}) {
  if (error is ApiException &&
      error.code == GroupExtrasRepository.mentorNoContractCode) {
    return l10n.groupFormMentorNoContract;
  }
  return formReasonMessage(
    l10n,
    error,
    fallback: isNew ? l10n.groupCreateError : l10n.groupEditError,
  );
}
