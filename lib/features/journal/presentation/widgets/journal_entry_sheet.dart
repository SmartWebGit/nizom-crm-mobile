import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category_label.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_audit_line.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_bonus_row.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_read_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grade_header.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grade_keys.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_type_badge.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';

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

/// Bottom sheet for one student's cell (DESIGN.md, "Шторка клетки"): who and which lesson, the
/// four attendance keys with words, the grade (keys 0–10, or a field and quick buttons 0–100 at an
/// exam), bonus points in one line, the comment (its category once there is one), "Cancel" and
/// "Save", and a note that only this cell is saved, at once.
///
/// Two ways to use it:
///  - the month table passes [onSave] and [editAttendance]: the sheet sends the change itself,
///    shows a failure inside and stays open, closes when the server agrees;
///  - without [onSave] the sheet closes with a [JournalEntryResult] and the caller keeps it.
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
    this.studentId = 0,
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

  /// Picks the color of the avatar. Never shown.
  final int studentId;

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

  /// Opens the sheet; `null` when it was dismissed (or, with [onSave], closed after saving).
  static Future<JournalEntryResult?> show(
    BuildContext context, {
    required String studentName,
    required double maxGrade,
    required AttendanceStatus? attendance,
    int studentId = 0,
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
    return showAppSheet<JournalEntryResult>(
      context,
      builder: (_) => JournalEntrySheet(
        studentName: studentName,
        studentId: studentId,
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
  late double? _grade = widget.grade;
  late double? _bonus = widget.bonusPoints;
  late final TextEditingController _examGrade = TextEditingController(
    text: formatScoreField(widget.grade),
  );
  late final TextEditingController _comment = TextEditingController(
    text: widget.comment ?? '',
  );
  late CommentCategory? _category = widget.category;
  late AttendanceStatus? _attendance = widget.attendance;
  bool _saving = false;
  String? _error;

  static const List<int> _quickScores = [100, 90, 80];

  LessonType get _type =>
      widget.maxGrade > 10 ? LessonType.exam : LessonType.regular;

  /// A grade needs a mark that is not "absent": the same rule as in the day list.
  bool get _gradeEnabled =>
      _attendance != null && _attendance != AttendanceStatus.absent;

  @override
  void dispose() {
    _examGrade.dispose();
    _comment.dispose();
    super.dispose();
  }

  /// `null` for an empty field. A comma is accepted as the decimal separator.
  static double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  /// A number from 0 to the top of the scale. A value that was already there (an old grade above
  /// the current scale) is left alone: only what the person typed is checked.
  String? _checkExam(String? value) {
    if (!_gradeEnabled) return null;
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final number = _parse(text);
    if (number != null && number == widget.grade) return null;
    if (number == null || number < 0 || number > widget.maxGrade) {
      return context.l10n.journalNumberRange(0, widget.maxGrade.toInt());
    }
    return null;
  }

  /// An absent student has no grade and no bonus: they are cleared, like on the web, and an old
  /// grade is zeroed on save.
  void _pickAttendance(AttendanceStatus status) {
    setState(() {
      _attendance = status;
      _error = null;
      if (status == AttendanceStatus.absent) {
        _grade = null;
        _bonus = null;
        _examGrade.clear();
      }
    });
  }

  void _setGrade(double? value) => setState(() {
    _grade = value == null || value <= 0 ? null : value;
    _error = null;
  });

  void _setExam(double value) {
    _examGrade.text = formatScoreField(value);
    _setGrade(value);
  }

  /// A value that is the same as before is not sent. A value the person took away is "no value":
  /// when the sheet saves on its own that is sent as 0 (the API reads `null` as "do not change",
  /// and the web clears a cell the same way). Without [JournalEntrySheet.onSave] there is no way
  /// to unset a value, so it stays "unchanged" there.
  double? _changedNumber(double? now, double? before) {
    if (now != null && now > 0) return now != before ? now : null;
    return widget.onSave != null && (before ?? 0) > 0 ? 0 : null;
  }

  JournalEntryResult _collect() {
    final absent = _attendance == AttendanceStatus.absent;
    final comment = _comment.text.trim();

    double? grade;
    double? bonus;
    if (_gradeEnabled) {
      grade = _changedNumber(_grade, widget.grade);
      bonus = _changedNumber(_bonus, widget.bonusPoints);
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
        Row(
          children: [
            InitialsAvatar(name: widget.studentName, id: widget.studentId),
            const SizedBox(width: AppSpacing.s2h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.studentName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: AppSpacing.s1h,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      JournalTypeBadge(type: _type),
                    ],
                  ),
                ],
              ),
            ),
            AppIconButton(
              icon: Icons.close_rounded,
              tooltip: context.l10n.actionClose,
              variant: AppIconButtonVariant.secondary,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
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
        variant: AppButtonVariant.outline,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }

  Widget _gradeInput() {
    final enabled = _gradeEnabled && !_saving;
    final max = widget.maxGrade.toInt();
    if (_type == LessonType.regular) {
      return JournalGradeKeys(
        value: _grade,
        max: max,
        onChanged: enabled ? (grade) => _setGrade(grade.toDouble()) : null,
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: AppTextField(
            controller: _examGrade,
            label: '0–$max',
            labelAbove: false,
            enabled: enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: _checkExam,
            onChanged: (value) => _setGrade(_parse(value)),
          ),
        ),
        for (final score in _quickScores) ...[
          const SizedBox(width: AppSpacing.s1h),
          Expanded(
            child: AppButton(
              label: '$score',
              size: AppButtonSize.medium,
              variant: AppButtonVariant.outline,
              onPressed: enabled ? () => _setExam(score.toDouble()) : null,
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _formBody(ThemeData theme) {
    final l10n = context.l10n;
    final changed = !_collect().isEmpty;
    final saves = widget.onSave != null;
    final hasComment = _comment.text.trim().isNotEmpty;

    return [
      if (widget.editAttendance) ...[
        StatusKeyRow(
          labeled: true,
          value: _attendance,
          onChanged: _saving ? null : _pickAttendance,
        ),
        const SizedBox(height: AppSpacing.s3),
      ],
      JournalGradeHeader(
        type: _type,
        attendance: _attendance,
        grade: _grade,
        showType: false,
      ),
      const SizedBox(height: AppSpacing.s1h),
      _gradeInput(),
      const SizedBox(height: AppSpacing.s3),
      JournalBonusRow(
        value: (_bonus ?? 0).round(),
        onChanged: _gradeEnabled && !_saving
            ? (value) => setState(() => _bonus = value.toDouble())
            : null,
      ),
      const SizedBox(height: AppSpacing.s3),
      AppTextField(
        controller: _comment,
        label: l10n.journalCommentStudentHint,
        labelAbove: false,
        enabled: !_saving,
        minLines: 1,
        maxLines: 5,
        onChanged: (_) => setState(() => _error = null),
      ),
      if (hasComment || _category != null) ...[
        const SizedBox(height: AppSpacing.s3),
        AppChoiceChips<CommentCategory>(
          label: l10n.journalEntryCategory,
          enabled: !_saving,
          value: _category,
          options: [
            for (final category in CommentCategory.values)
              AppSelectOption(value: category, label: category.label(l10n)),
          ],
          onChanged: (value) => setState(() => _category = value),
        ),
      ],
      if (_error != null) ...[
        const SizedBox(height: AppSpacing.s3),
        Text(
          _error!,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.s3),
      Row(
        children: [
          Expanded(
            flex: 2,
            child: AppButton(
              label: l10n.cancel,
              variant: AppButtonVariant.outline,
              onPressed: _saving ? null : () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            flex: 3,
            child: AppButton(
              label: !saves
                  ? l10n.journalEntryDone
                  : _saving
                  ? l10n.journalSaving
                  : changed
                  ? l10n.journalEntrySave
                  : l10n.journalNoChanges,
              loading: _saving,
              onPressed: _saving || (saves && !changed) ? null : _done,
            ),
          ),
        ],
      ),
      if (saves) ...[
        const SizedBox(height: AppSpacing.s2),
        Text(
          l10n.journalCellSavedNote,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppSheetFrame(
      header: _header(theme),
      gap: AppSpacing.s3,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.readOnly ? _readBody() : _formBody(theme),
        ),
      ),
    );
  }
}
