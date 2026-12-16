import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_preview.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';

/// The preview's problems (red, they stop the campaign) and warnings (yellow) about [fields] of
/// the form, each on its own strip; nothing when there are none. The server words them in the
/// app's language and gives no codes to word them here (`api/sms-campaigns.md`).
class SmsIssueNotes extends StatelessWidget {
  const SmsIssueNotes({super.key, required this.preview, required this.fields});

  final SmsCampaignPreview? preview;
  final Set<String> fields;

  @override
  Widget build(BuildContext context) {
    final preview = this.preview;
    if (preview == null) return const SizedBox.shrink();
    final notes = [
      for (final issue in preview.problems)
        if (fields.contains(issue.field))
          SmsNote(
            icon: LucideIcons.circleAlert,
            tone: AppTone.error,
            text: issue.message,
          ),
      for (final issue in preview.warnings)
        if (fields.contains(issue.field))
          SmsNote(icon: LucideIcons.triangleAlert, text: issue.message),
    ];
    if (notes.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s1h,
        children: notes,
      ),
    );
  }
}
