import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';

/// The screen of what an SMS is about; `null` when it has no screen of its own (a payment) or
/// [role] may not open it.
String? smsRelatedLocation(SmsLog log, Role? role) {
  final id = log.relatedEntityId;
  if (id == null || role == null) return null;
  final location = switch (log.relatedEntityType) {
    SmsRelatedEntityType.group => '${AppRoutes.groups}/$id',
    SmsRelatedEntityType.clusterGroup => AppRoutes.cohort(id),
    SmsRelatedEntityType.task => AppRoutes.task(id),
    SmsRelatedEntityType.payrollRecord => AppRoutes.salaryRecord(id),
    SmsRelatedEntityType.transaction ||
    SmsRelatedEntityType.accountLog ||
    null => null,
  };
  return location != null && canAccessPath(role, location) ? location : null;
}
