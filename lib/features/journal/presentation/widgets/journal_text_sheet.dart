import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// Bottom sheet with one text field: the topic or the homework of a lesson. The field opens only
/// here, so the day screen shows no keyboard until the mentor taps a row.
///
/// The sheet does not save anything: it closes with the new text (trimmed), and the caller puts it
/// in the draft. It closes with `null` when dismissed or cancelled, so nothing changes.
class JournalTextSheet extends StatefulWidget {
  const JournalTextSheet({
    super.key,
    required this.label,
    required this.initial,
    required this.maxLength,
    this.hint,
    this.minLines = 3,
    this.maxLines = 8,
  });

  /// Title of the sheet and label of the field (the same words: "Lesson topic").
  final String label;
  final String? hint;
  final String initial;

  /// The API takes up to this many characters.
  final int maxLength;
  final int minLines;
  final int maxLines;

  /// Opens the sheet; the result is the new text, `null` when nothing was confirmed.
  static Future<String?> show(
    BuildContext context, {
    required String label,
    required String initial,
    required int maxLength,
    String? hint,
    int minLines = 3,
    int maxLines = 8,
  }) {
    return showAppSheet<String>(
      context,
      builder: (_) => JournalTextSheet(
        label: label,
        hint: hint,
        initial: initial,
        maxLength: maxLength,
        minLines: minLines,
        maxLines: maxLines,
      ),
    );
  }

  @override
  State<JournalTextSheet> createState() => _JournalTextSheetState();
}

class _JournalTextSheetState extends State<JournalTextSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // The keyboard opens with the sheet: the person tapped the row to type.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          0,
          AppSpacing.screenH,
          AppSpacing.s4 + keyboard,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.label, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.s4),
            AppTextField(
              controller: _controller,
              focusNode: _focus,
              label: widget.label,
              hint: widget.hint,
              keyboardType: TextInputType.multiline,
              minLines: widget.minLines,
              maxLines: widget.maxLines,
              inputFormatters: [
                LengthLimitingTextInputFormatter(widget.maxLength),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            AppButton(
              label: l10n.journalEntryDone,
              icon: Icons.check,
              onPressed: _done,
            ),
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: l10n.cancel,
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
