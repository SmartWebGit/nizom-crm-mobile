import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/student_sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_row.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonLog = SmsLog(
  id: 0,
  status: SmsLogStatus.sent,
  text: 'Hello! Your lesson starts tomorrow at 16:00.',
  phoneNumber: '992900000000',
  recipientName: 'Student Full Name',
  event: SmsEventType.custom,
);

/// Every SMS about one student, newest first: "All SMS" of the staff's card of the student.
class StudentSmsScreen extends ConsumerWidget {
  const StudentSmsScreen({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.studentSmsTitle),
      ),
      body: PagedListView<SmsLog>(
        value: ref.watch(studentSmsProvider(studentId)),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          AppSpacing.s3,
          AppSpacing.screenH,
          AppSpacing.s5,
        ),
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.studentSmsEmpty,
        placeholder: _skeletonLog,
        onRefresh: () => ref.refresh(studentSmsProvider(studentId).future),
        onLoadMore: () =>
            ref.read(studentSmsProvider(studentId).notifier).loadMore(),
        itemBuilder: (context, log) => SmsLogRow(
          log: log,
          onTap: () => SmsLogSheet.show(context, log, studentLink: false),
        ),
      ),
    );
  }
}
