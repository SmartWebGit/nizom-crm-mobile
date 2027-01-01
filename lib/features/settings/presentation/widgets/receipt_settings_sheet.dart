import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_settings.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/providers/settings_providers.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/widgets/receipt_text_labels.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "Receipt settings": printing on or off, the paper and the receipt's texts; "Show the receipt"
/// draws it on the server exactly as the printer will, with the values not yet saved.
class ReceiptSettingsSheet extends ConsumerStatefulWidget {
  const ReceiptSettingsSheet({super.key, required this.settings});

  final ReceiptSettings settings;

  static Future<void> show(BuildContext context, ReceiptSettings settings) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => ReceiptSettingsSheet(settings: settings),
      );

  @override
  ConsumerState<ReceiptSettingsSheet> createState() =>
      _ReceiptSettingsSheetState();
}

class _ReceiptSettingsSheetState extends ConsumerState<ReceiptSettingsSheet>
    with SheetSubmit<ReceiptSettingsSheet> {
  late final _fields = {
    for (final field in ReceiptTextField.values)
      field: TextEditingController(text: widget.settings.text(field)),
  };
  late bool _enabled = widget.settings.isEnabled;
  late int _paper = widget.settings.paperWidthMm;
  Uint8List? _preview;
  bool _previewing = false;
  bool _previewFailed = false;

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  ReceiptSettings get _form => ReceiptSettings(
    texts: {for (final entry in _fields.entries) entry.key: entry.value.text},
    paperWidthMm: _paper,
    isEnabled: _enabled,
  );

  void _edited() {
    clearSubmitError();
    if (_preview != null) setState(() => _preview = null);
  }

  Future<void> _showPreview() async {
    if (_previewing) return;
    setState(() {
      _previewing = true;
      _previewFailed = false;
    });
    try {
      final bytes = await ref
          .read(settingsActionsProvider)
          .previewReceipt(_form);
      if (mounted) setState(() => _preview = Uint8List.fromList(bytes));
    } on Object {
      if (mounted) {
        setState(() => _previewFailed = true);
        refusedFormFeedback();
      }
    } finally {
      if (mounted) setState(() => _previewing = false);
    }
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final form = _form;
    await submitAndClose(() async {
      await ref.read(settingsActionsProvider).saveReceipt(form);
      messenger.showSuccess(l10n.settingsReceiptSaved);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    final preview = _preview;
    const gap = SizedBox(height: AppSpacing.s3);
    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [
        _enabled,
        _paper,
        for (final field in ReceiptTextField.values) _fields[field]!.text,
      ],
      child: AppSheetFrame(
        title: l10n.settingsReceiptTitle,
        footer: AppButton(
          label: l10n.settingsReceiptSave,
          loading: submitting,
          locked: isReadOnly,
          onPressed: submitting ? null : _save,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.settingsReceiptEnabled)),
                AppSwitch(
                  value: _enabled,
                  onChanged: enabled
                      ? (value) {
                          setState(() => _enabled = value);
                          _edited();
                        }
                      : null,
                ),
              ],
            ),
            gap,
            Text(l10n.settingsReceiptPaper, style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.s1h),
            AppSegmented<int>(
              segments: [
                for (final mm in ReceiptSettings.paperWidths)
                  AppSegment(
                    value: mm,
                    label: l10n.settingsReceiptPaperMm('$mm'),
                  ),
              ],
              selected: _paper,
              onChanged: (mm) {
                if (!enabled) return;
                setState(() => _paper = mm);
                _edited();
              },
            ),
            gap,
            Text(
              l10n.settingsReceiptDefaultHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            for (final (sectionTitle, fields) in [
              (
                l10n.settingsReceiptSectionCompany,
                const [
                  ReceiptTextField.headerTitle,
                  ReceiptTextField.companyName,
                  ReceiptTextField.taxNumber,
                  ReceiptTextField.rma,
                  ReceiptTextField.rsb,
                ],
              ),
              (
                l10n.settingsReceiptSectionContacts,
                const [
                  ReceiptTextField.addressLine1,
                  ReceiptTextField.addressLine2,
                  ReceiptTextField.phoneNumber,
                ],
              ),
              (
                l10n.settingsReceiptSectionFooter,
                const [
                  ReceiptTextField.additionalInfo,
                  ReceiptTextField.cashierLabel,
                  ReceiptTextField.footerText,
                ],
              ),
            ]) ...[
              const SizedBox(height: AppSpacing.s4),
              SectionDivider(label: sectionTitle),
              for (final field in fields) ...[
                gap,
                AppTextField(
                  controller: _fields[field]!,
                  label: field.label(l10n),
                  enabled: enabled,
                  keyboardType: field == ReceiptTextField.phoneNumber
                      ? TextInputType.phone
                      : TextInputType.text,
                  onChanged: (_) => _edited(),
                ),
              ],
            ],
            const SizedBox(height: AppSpacing.s4),
            AppButton(
              label: l10n.settingsReceiptPreview,
              icon: LucideIcons.receipt,
              variant: AppButtonVariant.outline,
              loading: _previewing,
              onPressed: _previewing || submitting ? null : _showPreview,
            ),
            if (_previewFailed) ...[
              gap,
              AppErrorPlate(message: l10n.settingsReceiptPreviewError),
            ],
            if (preview != null) ...[
              gap,
              Center(child: Image.memory(preview, fit: BoxFit.contain)),
            ],
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.settingsReceiptError,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
