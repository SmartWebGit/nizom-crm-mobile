import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/rounded_payout_note.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_rounding_choice.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_link.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The people ticked in [SalaryPeopleSheet] and, when approving, whether to keep the exact sums.
typedef SalaryPick = ({List<PayrollCloseRow> rows, bool exact});

/// Whom to approve or to pay. Everyone is ticked at first, so "all of them" is still two presses.
class SalaryPeopleSheet extends StatefulWidget {
  const SalaryPeopleSheet({
    super.key,
    required this.rows,
    required this.approving,
  });

  /// Rows with a record, all eligible for the step.
  final List<PayrollCloseRow> rows;

  /// Approving asks about rounding and names what is wrong with a month; paying does not.
  final bool approving;

  /// The server takes no more records in one request.
  static const maxPeople = 200;

  /// `null`: closed without going on.
  static Future<SalaryPick?> show(
    BuildContext context, {
    required List<PayrollCloseRow> rows,
    required bool approving,
  }) => showAppSheet<SalaryPick>(
    context,
    guarded: true,
    builder: (_) => SalaryPeopleSheet(rows: rows, approving: approving),
  );

  @override
  State<SalaryPeopleSheet> createState() => _SalaryPeopleSheetState();
}

class _SalaryPeopleSheetState extends State<SalaryPeopleSheet> {
  /// Everyone, or as many as the server takes at once: the rest are left for the next press.
  late final List<int> _all = [
    for (final row in widget.rows.take(SalaryPeopleSheet.maxPeople))
      row.recordId!,
  ];
  late final Set<int> _ids = {..._all};
  bool _exact = false;

  void _toggle(int id) {
    if (!_ids.contains(id) && _ids.length >= SalaryPeopleSheet.maxPeople) {
      ScaffoldMessenger.of(
        context,
      ).showWarning(context.l10n.salaryPickLimit(SalaryPeopleSheet.maxPeople));
      return;
    }
    setState(() {
      if (!_ids.remove(id)) _ids.add(id);
    });
  }

  void _toggleAll() => setState(() {
    final everyone = _ids.length == _all.length;
    _ids.clear();
    if (!everyone) _ids.addAll(_all);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final approving = widget.approving;
    final picked = [
      for (final row in widget.rows)
        if (_ids.contains(row.recordId)) row,
    ];
    final hasDirams =
        approving &&
        picked.any(
          (row) =>
              RoundedPayoutNote.differs(row.netAmount, row.roundedNetAmount),
        );
    // The sum of the rounded rows, not the rounded sum: that is what is paid.
    final total = picked.fold<num>(
      0,
      (sum, row) =>
          sum +
          (approving && !_exact
              ? row.roundedNetAmount ?? row.netAmount
              : row.netAmount),
    );
    final attention = picked
        .where((row) => row.level != PayrollCloseLevel.ready)
        .length;

    return UnsavedSheetGuard(
      values: () => [...(_ids.toList()..sort()), _exact],
      child: AppSheetFrame(
        title: approving ? l10n.salaryPickApprove : l10n.salaryPickPay,
        subtitle: l10n.salaryPickCount(picked.length, widget.rows.length),
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasDirams) ...[
              SalaryRoundingChoice(
                exact: _exact,
                onChanged: (exact) => setState(() => _exact = exact),
              ),
              const SizedBox(height: AppSpacing.s2),
            ],
            FinanceLine(
              label: l10n.payslipToPay,
              value: formatTjs(total),
              strong: true,
            ),
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: approving
                  ? l10n.salaryApproveMany(picked.length)
                  : l10n.salaryPickNext,
              onPressed: picked.isEmpty
                  ? null
                  : () =>
                        Navigator.of(context)
                            .pop<SalaryPick>((rows: picked, exact: _exact)),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (approving) ...[
              Text(
                attention == 0
                    ? l10n.salaryApproveManyMessage
                    : l10n.salaryApproveManyAttention(attention),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.s2),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppTextLink(
                button: AppButton(
                  label: picked.length == _all.length
                      ? l10n.salaryPickClear
                      : l10n.groupSelectAll,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.medium,
                  onPressed: _toggleAll,
                ),
              ),
            ),
            for (final row in widget.rows) ...[
              AppTile(
                title: row.fullName,
                state: _ids.contains(row.recordId)
                    ? TileState.selected
                    : TileState.normal,
                subtitle: approving && row.issues.isNotEmpty
                    ? row.issues.map((issue) => issue.label(l10n)).join(' · ')
                    : null,
                subtitleMaxLines: 3,
                leading: Icon(
                  _ids.contains(row.recordId)
                      ? LucideIcons.circleCheck
                      : LucideIcons.circle,
                ),
                trailing: Text(
                  // What this person adds to the total below.
                  formatTjs(
                    approving && !_exact
                        ? row.roundedNetAmount ?? row.netAmount
                        : row.netAmount,
                  ),
                  style: theme.textTheme.titleSmall,
                ),
                showChevron: false,
                onTap: () => _toggle(row.recordId!),
              ),
              const SizedBox(height: AppSpacing.s2),
            ],
          ],
        ),
      ),
    );
  }
}
