import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_export_period.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:share_plus/share_plus.dart';

/// "Export journal": an Excel file of the group's journal for any period «from — to»
/// (`POST /Export/journal`), as on the web. Starts with the month on screen, 1st to last day; the
/// file goes to the system "Share" sheet, from where it is opened or saved.
class JournalExportSheet extends ConsumerStatefulWidget {
  const JournalExportSheet({
    super.key,
    required this.groupId,
    required this.month,
  });

  final int groupId;
  final JournalMonth month;

  static Future<void> show(
    BuildContext context, {
    required int groupId,
    required JournalMonth month,
  }) {
    return showAppSheet<void>(
      context,
      builder: (_) => JournalExportSheet(groupId: groupId, month: month),
    );
  }

  @override
  ConsumerState<JournalExportSheet> createState() => _JournalExportSheetState();
}

class _JournalExportSheetState extends ConsumerState<JournalExportSheet> {
  late JournalExportPeriod _period = JournalExportPeriod.ofMonth(widget.month);
  bool _busy = false;

  static const _xlsx =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  String? _periodError(AppLocalizations l10n) => switch (_period.error) {
    JournalExportPeriodError.fromAfterTo => l10n.journalExportFromAfterTo,
    JournalExportPeriodError.tooLong => l10n.journalExportTooLong,
    null => null,
  };

  Future<void> _export() async {
    if (_busy || _period.error != null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final period = _period;

    setState(() => _busy = true);
    try {
      final bytes = await ref
          .read(journalActionsProvider)
          .exportJournal(widget.groupId, from: period.from, to: period.to);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: _xlsx)],
          fileNameOverrides: [period.fileName],
        ),
      );
      navigator.pop();
    } on ApiException catch (error) {
      messenger.showError(
        error.kind == ApiErrorKind.notFound
            ? l10n.journalExportEmpty
            : errorMessage(l10n, error),
      );
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _periodError(l10n);

    return AppSheetFrame(
      title: l10n.journalExportTitle,
      subtitle: l10n.journalExportHint,
      footer: AppButton(
        label: l10n.journalExportButton,
        icon: LucideIcons.download,
        loading: _busy,
        onPressed: _busy || error != null ? null : _export,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppDatePickerField(
            label: l10n.journalExportFrom,
            value: _period.from,
            onChanged: (date) =>
                setState(() => _period = _period.copyWith(from: date)),
          ),
          const SizedBox(height: AppSpacing.s3),
          AppDatePickerField(
            label: l10n.journalExportTo,
            value: _period.to,
            errorText: error,
            onChanged: (date) =>
                setState(() => _period = _period.copyWith(to: date)),
          ),
        ],
      ),
    );
  }
}
