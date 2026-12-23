import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';

/// "5 SMS did not go: the balance ran out". Shown only while the balance is still empty
/// (`SmsSummary.isBalanceOut`).
class SmsBlockedNote extends StatelessWidget {
  const SmsBlockedNote({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => SmsNote(
    icon: LucideIcons.ban,
    tone: AppTone.error,
    text: context.l10n.smsSummaryBlocked(count),
  );
}
