import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/salary_month_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/salary_year_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';
import 'package:nizom_crm_mobile/shared/widgets/list_entrance.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// "Моя зарплата" (DESIGN.md, "Экраны"): the title, years as a segment, a green card with what was
/// paid in the year and how many months, then the months as rows with the sum and the status
/// (`GET /api/MyPayroll/records`). A bottom-bar tab for the mentor; also pushed from the profile.
class MentorSalaryScreen extends ConsumerStatefulWidget {
  const MentorSalaryScreen({super.key});

  @override
  ConsumerState<MentorSalaryScreen> createState() => _MentorSalaryScreenState();
}

class _MentorSalaryScreenState extends ConsumerState<MentorSalaryScreen> {
  /// `null`: the newest year that has records.
  int? _year;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final payrollAsync = ref.watch(mentorPayrollProvider(null));
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      appBar: canPop ? AppBar() : null,
      body: SafeArea(
        top: !canPop,
        bottom: false,
        child: AppRefresh(
          onRefresh: () async {
            ref.invalidate(mentorPayrollProvider(null));
            await ref.read(mentorPayrollProvider(null).future);
          },
          child: ListView(
            padding: context.screenPadding,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.mentorSalaryTitle,
                        style: textTheme.titleLarge,
                      ),
                    ),
                  ),
                  ..._yearSwitch(payrollAsync.value),
                ],
              ),
              const SizedBox(height: AppSpacing.s1h),
              Text(
                l10n.salaryAppearsHint,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              AsyncBlock<List<MentorSalaryItem>>(
                value: payrollAsync,
                onRetry: () => ref.invalidate(mentorPayrollProvider(null)),
                isEmpty: (list) => list.isEmpty,
                emptyMessage: l10n.mentorNoSalary,
                emptyIcon: LucideIcons.banknote,
                loading: const SkeletonTileList(itemCount: 4, avatar: false),
                data: _months,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<int> _years(List<MentorSalaryItem> items) =>
      (items.map((item) => item.year).toSet().toList()
        ..sort((a, b) => b.compareTo(a)));

  List<Widget> _yearSwitch(List<MentorSalaryItem>? items) {
    if (items == null) return const [];
    final years = _years(items).take(3).toList();
    if (years.length < 2) return const [];
    return [
      SizedBox(
        width: 64.0 * years.length,
        child: AppSegmented<int>(
          segments: [
            for (final year in years) AppSegment(value: year, label: '$year'),
          ],
          selected: _year ?? years.first,
          onChanged: (year) => setState(() => _year = year),
        ),
      ),
    ];
  }

  Widget _months(List<MentorSalaryItem> items) {
    final years = _years(items);
    final year = _year ?? years.first;
    final ofYear = items.where((item) => item.year == year).toList()
      ..sort((a, b) => b.month.compareTo(a.month));
    final paid = ofYear.where((item) => item.status == PayrollStatus.paid);
    // The center is only worth showing when the salary comes from several centers.
    final showCenter = items.map((item) => item.centerName).toSet().length > 1;

    return ListEntrance(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SalaryYearCard(
            year: year,
            paid: paid.fold<num>(0, (sum, item) => sum + item.amount),
            months: paid.length,
          ),
          const SizedBox(height: AppSpacing.s3),
          for (final (index, item) in ofYear.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s1h),
            FadeSlideIn(
              index: index,
              child: SalaryMonthRow(
                item: item,
                showCenter: showCenter,
                label: item.status.label(context.l10n),
                tone: item.status.tone,
                onTap: item.status.hasPayslip
                    ? () => context.push(
                        '${AppRoutes.mySalary}/${item.payrollRecordId}',
                      )
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
