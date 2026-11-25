import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/comment_category.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

import 'journal_attendance_picker.dart';
import 'journal_audit_line.dart';
import 'journal_entry_read_view.dart';

/// What the sheet changed. A field is `null` when the person left it alone, so only real changes
/// are carried (a comment sent again would change its author on the server).
class JournalEntryResult {
  const JournalEntryResult({
    this.attendance,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
  });

  final AttendanceStatus? attendance;
  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;

  /// The person pressed the button without changing anything.
  bool get isEmpty =>
      attendance == null &&
      grade == null &&
      bonusPoints == null &&
      comment == null &&
      category == null;
}

/// Sends what the sheet changed. Throws `ApiException` to keep the sheet open with the reason.
typedef JournalEntrySave = Future<void> Function(JournalEntryResult result);

/// Bottom sheet for one student's cell: attendance (when the sheet is allowed to change it), grade,
/// bonus (0–30), comment with its category, and who touched the cell last.
///
/// Two ways to use it:
///  - the day list passes no [onSave]: the sheet closes with a [JournalEntryResult] and the list
///    keeps it in its draft. The attendance stays on the chip of the row ([editAttendance] is off);
///  - the month table passes [onSave] and [editAttendance]: the sheet sends the change itself,
///    shows a failure inside and stays open, closes when the server agrees.
///
/// With [readOnly] the cell is shown as text, with no fields.
///
/// The grade and the bonus are off for an absent or not marked student (the web does the same):
/// only the comment can be written.
class JournalEntrySheet extends StatefulWidget {
  const JournalEntrySheet({
    super.key,
    required this.studentName,
    required this.maxGrade,
    required this.attendance,
    this.subtitle,
    this.editAttendance = false,
    this.readOnly = false,
    this.onSave,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
    this.audit,
  });

  final String studentName;

  /// Under the name: which lesson this is.
  final String? subtitle;

  /// 100 for an exam, 10 for other lessons (`LessonType.maxGrade`).
  final double maxGrade;

  /// `null`: not marked yet.
  final AttendanceStatus? attendance;
  final bool editAttendance;
  final bool readOnly;
  final JournalEntrySave? onSave;
  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;
  final AuditStamp? audit;

  static const double maxBonus = 30;

  /// Opens the sheet; `null` when it was dismissed (or, with [onSave], closed after saving).
  static Future<JournalEntryResult?> show(
    BuildContext context, {
    required String studentName,
    required double maxGrade,
    required AttendanceStatus? attendance,
    String? subtitle,
    bool editAttendance = false,
    bool readOnly = false,
    JournalEntrySave? onSave,
    double? grade,
    double? bonusPoints,
    String? comment,
    CommentCategory? category,
    AuditStamp? audit,
  }) {
    return showModalBottomSheet<JournalEntryResult>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => JournalEntrySheet(
        studentName: studentName,
        subtitle: subtitle,
        maxGrade: maxGrade,
        attendance: attendance,
        editAttendance: editAttendance,
        readOnly: readOnly,
        onSave: onSave,
        grade: grade,
        bonusPoints: bonusPoints,
        comment: comment,
        category: category,
        audit: audit,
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
  late AttendanceStatus? _attendance = widget.attendance;
  bool _saving = false;
  String? _error;

  static final List<TextInputFormatter> _numberFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  ];

  /// A grade needs a mark that is not "absent": the same rule as in the day list.
  bool get _gradeEnabled =>
      _attendance != null && _attendance != AttendanceStatus.absent;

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
    if (!_gradeEnabled) return null;
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final number = _parse(text);
    if (number != null && number == initial) return null;
    if (number == null || number < 0 || number > max) {
      return context.l10n.journalNumberRange(0, max.toInt());
    }
    return null;
  };

  /// The attendance can be changed in the sheet. An absent student has no grade and no bonus: the
  /// fields are cleared, like on the web, and an old grade is zeroed on save.
  void _pickAttendance(AttendanceStatus status) {
    setState(() {
      _attendance = status;
      _error = null;
      if (status == AttendanceStatus.absent) {
        _grade.clear();
        _bonus.clear();
      }
    });
  }

  /// A field that is the same as before is not sent. A field the person emptied is "no value":
  /// when the sheet saves on its own that is sent as 0 (the API reads `null` as "do not change",
  /// and the web clears a cell the same way). In the day list there is no way to unset a draft
  /// value, so it stays "unchanged" there.
  double? _changedNumber(
    TextEditingController controller,
    double? before, {
    required bool clearsToZero,
  }) {
    final value = _parse(controller.text);
    if (value != null) return value != before ? value : null;
    return clearsToZero && (before ?? 0) > 0 ? 0 : null;
  }

  JournalEntryResult _collect() {
    final saves = widget.onSave != null;
    final absent = _attendance == AttendanceStatus.absent;
    final comment = _comment.text.trim();

    double? grade;
    double? bonus;
    if (_gradeEnabled) {
      grade = _changedNumber(_grade, widget.grade, clearsToZero: saves);
      bonus = _changedNumber(_bonus, widget.bonusPoints, clearsToZero: saves);
    } else if (absent && widget.editAttendance) {
      grade = (widget.grade ?? 0) > 0 ? 0 : null;
      bonus = (widget.bonusPoints ?? 0) > 0 ? 0 : null;
    }

    return JournalEntryResult(
      attendance: _attendance != widget.attendance ? _attendance : null,
      grade: grade,
      bonusPoints: bonus,
      comment: comment.isNotEmpty && comment != (widget.comment ?? '')
          ? comment
          : null,
      category: _category != widget.category ? _category : null,
    );
  }

  Future<void> _done() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final result = _collect();
    final save = widget.onSave;
    if (save == null) {
      Navigator.of(context).pop(result);
      return;
    }
    if (result.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await save(result);
      if (mounted) Navigator.of(context).pop(result);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = errorMessage(context.l10n, error);
      });
    }
  }

  Widget _header(ThemeData theme) {
    final subtitle = widget.subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.studentName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium,
        ),
        if (subtitle != null)
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        JournalAuditLine(audit: widget.audit),
      ],
    );
  }

  List<Widget> _readBody() {
    return [
      JournalEntryReadView(
        attendance: widget.attendance,
        grade: widget.grade,
        bonusPoints: widget.bonusPoints,
        comment: widget.comment,
        category: widget.category,
      ),
      const SizedBox(height: AppSpacing.s4),
      AppButton(
        label: context.l10n.journalEntryClose,
        variant: AppButtonVariant.tonal,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }

  List<Widget> _formBody(ThemeData theme) {
    final l10n = context.l10n;
    final maxGradeText = widget.maxGrade.toInt();

    return [
      if (widget.editAttendance) ...[
        AppLabeledField(
          label: l10n.journalEntryAttendance,
          child: JournalAttendancePicker(
            value: _attendance,
            onChanged: _saving ? (_) {} : _pickAttendance,
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
      ],
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppTextField(
              controller: _grade,
              label: l10n.gradeLabel,
              hint: '0–$maxGradeText',
              labelAbove: true,
              enabled: _gradeEnabled && !_saving,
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
              enabled: _gradeEnabled && !_saving,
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
      if (!_gradeEnabled) ...[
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
        enabled: !_saving,
        minLines: 2,
        maxLines: 5,
      ),
      const SizedBox(height: AppSpacing.s3),
      AppSelect<CommentCategory>(
        label: l10n.journalEntryCategory,
        hint: l10n.notSpecified,
        labelAbove: true,
        value: _category,
        options: [
          for (final category in CommentCategory.values)
            AppSelectOption(value: category, label: category.label(l10n)),
        ],
        onChanged: (value) {
          if (!_saving && value != null) setState(() => _category = value);
        },
      ),
      if (_error != null) ...[
        const SizedBox(height: AppSpacing.s3),
        Text(
          _error!,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.s4),
      AppButton(
        label: widget.onSave == null
            ? l10n.journalEntryDone
            : l10n.journalEntrySave,
        icon: Icons.check,
        loading: _saving,
        onPressed: _saving ? null : _done,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
              _header(theme),
              const SizedBox(height: AppSpacing.s4),
              ...(widget.readOnly ? _readBody() : _formBody(theme)),
            ],
          ),
        ),
      ),
    );
  }
}
