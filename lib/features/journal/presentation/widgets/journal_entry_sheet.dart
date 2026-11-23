import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/comment_category.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// What the sheet changed. A field is `null` when the person left it alone, so the draft only
/// carries real changes (a comment sent again would change its author on the server).
class JournalEntryResult {
  const JournalEntryResult({
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
  });

  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;
}

/// Bottom sheet for one student's cell: grade, bonus (0–30), comment and its category.
/// The attendance is not here, it is one tap on the chip in the row.
///
/// For an absent student the grade and the bonus are off (the web does the same): only the
/// comment can be written.
class JournalEntrySheet extends StatefulWidget {
  const JournalEntrySheet({
    super.key,
    required this.studentName,
    required this.maxGrade,
    required this.gradeEnabled,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
  });

  final String studentName;

  /// 100 for an exam, 10 for other lessons (`LessonType.maxGrade`).
  final double maxGrade;
  final bool gradeEnabled;
  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;

  static const double maxBonus = 30;

  /// Opens the sheet; `null` when it was dismissed.
  static Future<JournalEntryResult?> show(
    BuildContext context, {
    required String studentName,
    required double maxGrade,
    required bool gradeEnabled,
    double? grade,
    double? bonusPoints,
    String? comment,
    CommentCategory? category,
  }) {
    return showModalBottomSheet<JournalEntryResult>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => JournalEntrySheet(
        studentName: studentName,
        maxGrade: maxGrade,
        gradeEnabled: gradeEnabled,
        grade: grade,
        bonusPoints: bonusPoints,
        comment: comment,
        category: category,
      ),
    );
  }

  @override
  State<JournalEntrySheet> createState() => _JournalEntrySheetState();
}

class _JournalEntrySheetState extends State<JournalEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _grade = TextEditingController(
    text: _format(widget.grade),
  );
  late final TextEditingController _bonus = TextEditingController(
    text: _format(widget.bonusPoints),
  );
  late final TextEditingController _comment = TextEditingController(
    text: widget.comment ?? '',
  );
  late CommentCategory? _category = widget.category;

  static final List<TextInputFormatter> _numberFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  ];

  @override
  void dispose() {
    _grade.dispose();
    _bonus.dispose();
    _comment.dispose();
    super.dispose();
  }

  static String _format(double? value) {
    if (value == null) return '';
    return value % 1 == 0 ? value.toInt().toString() : value.toString();
  }

  /// `null` for an empty field. A comma is accepted as the decimal separator.
  static double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  /// A number from 0 to [max]. A value that was already there (an old grade above the current
  /// scale) is left alone: only what the person typed is checked.
  String? Function(String?) _validator(double max, double? initial) => (value) {
    if (!widget.gradeEnabled) return null;
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final number = _parse(text);
    if (number != null && number == initial) return null;
    if (number == null || number < 0 || number > max) {
      return context.l10n.journalNumberRange(0, max.toInt());
    }
    return null;
  };

  void _done() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final grade = widget.gradeEnabled ? _parse(_grade.text) : null;
    final bonus = widget.gradeEnabled ? _parse(_bonus.text) : null;
    final comment = _comment.text.trim();
    Navigator.of(context).pop(
      JournalEntryResult(
        grade: grade != null && grade != widget.grade ? grade : null,
        bonusPoints: bonus != null && bonus != widget.bonusPoints ? bonus : null,
        comment: comment.isNotEmpty && comment != (widget.comment ?? '')
            ? comment
            : null,
        category: _category != widget.category ? _category : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maxGradeText = widget.maxGrade.toInt();

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s4,
          0,
          AppSpacing.s4,
          AppSpacing.s4 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.studentName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.s4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _grade,
                      label: l10n.gradeLabel,
                      hint: '0–$maxGradeText',
                      labelAbove: true,
                      enabled: widget.gradeEnabled,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      inputFormatters: _numberFormatters,
                      validator: _validator(widget.maxGrade, widget.grade),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: AppTextField(
                      controller: _bonus,
                      label: l10n.journalEntryBonus,
                      hint: '0–${JournalEntrySheet.maxBonus.toInt()}',
                      labelAbove: true,
                      enabled: widget.gradeEnabled,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      inputFormatters: _numberFormatters,
                      validator: _validator(
                        JournalEntrySheet.maxBonus,
                        widget.bonusPoints,
                      ),
                    ),
                  ),
                ],
              ),
              if (!widget.gradeEnabled) ...[
                const SizedBox(height: AppSpacing.s2),
                Text(
                  l10n.journalGradeAbsentNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s3),
              AppTextField(
                controller: _comment,
                label: l10n.journalEntryComment,
                hint: l10n.journalEntryCommentHint,
                labelAbove: true,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.s3),
              AppSelect<CommentCategory>(
                label: l10n.journalEntryCategory,
                value: _category,
                options: [
                  for (final category in CommentCategory.values)
                    AppSelectOption(
                      value: category,
                      label: category.label(l10n),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: AppSpacing.s4),
              AppButton(
                label: l10n.journalEntryDone,
                icon: Icons.check,
                onPressed: _done,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
