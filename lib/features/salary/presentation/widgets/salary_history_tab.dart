import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_event.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_event_text.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_timeline.dart';

/// "История" of a record: counted, corrected, approved, paid, each with who, when and why. The
/// oldest first, so it reads down to where the month is now.
class SalaryHistoryTab extends StatelessWidget {
  const SalaryHistoryTab({super.key, required this.events});

  /// As the server gives them, the newest first.
  final List<PayrollEvent> events;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: AppTimeline(
        steps: [
          for (final event in events.reversed)
            (title: event.title(l10n), meta: event.meta),
        ],
      ),
    );
  }
}
