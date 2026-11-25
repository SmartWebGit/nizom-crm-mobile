import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/dashed_border.dart';

import 'journal_status_style.dart';

/// What the squares of the month table mean: the four statuses, "not marked", a comment, and (when
/// the month has one) an exam. It wraps onto as many lines as the screen needs.
class JournalGridLegend extends StatelessWidget {
  const JournalGridLegend({super.key, required this.hasExam});

  /// The month has an exam, so its mark in the header is explained too.
  final bool hasExam;

  static const double _swatch = 20;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final muted = theme.colorScheme.onSurfaceVariant;

    return Wrap(
      spacing: AppSpacing.s4,
      runSpacing: AppSpacing.s2,
      children: [
        for (final status in AttendanceStatus.values)
          _item(
            context,
            label: status.label(l10n),
            swatch: _statusSwatch(context, status),
          ),
        _item(
          context,
          label: l10n.journalNotMarked,
          swatch: SizedBox(
            width: _swatch,
            height: _swatch,
            child: DashedBorder(
              color: colors.inputBorder,
              radius: AppRadius.sm,
              child: const SizedBox.shrink(),
            ),
          ),
        ),
        _item(
          context,
          label: l10n.journalEntryComment,
          swatch: Icon(Icons.chat_bubble, size: 14, color: colors.primaryText),
        ),
        if (hasExam)
          _item(
            context,
            label: l10n.lessonTypeExam,
            swatch: Icon(Icons.school_outlined, size: 14, color: muted),
          ),
      ],
    );
  }

  Widget _statusSwatch(BuildContext context, AttendanceStatus status) {
    final style = JournalStatusStyle.of(context, status);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.fill,
        borderRadius: AppRadius.smBorder,
      ),
      child: SizedBox(
        width: _swatch,
        height: _swatch,
        child: Icon(style.icon, size: 14, color: style.text),
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required String label,
    required Widget swatch,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: _swatch,
          height: _swatch,
          child: Center(child: swatch),
        ),
        const SizedBox(width: AppSpacing.s1 + 2),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
