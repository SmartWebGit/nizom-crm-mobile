import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_entry_change.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_bonus_row.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_actions.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_comment.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_grade.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_header.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_held_window_note.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key_row.dart';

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
/// A cell that cannot be changed is shown by `JournalEntryReadSheet`.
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
    this.onSave,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
    this.audit,
    this.heldWindowClosed = false,
    this.onHistory,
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
  final JournalEntrySave? onSave;
  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;
  final AuditStamp? audit;

  /// The marks will not make the lesson held any more: a note says so (`isHeldWindowClosed`).
  final bool heldWindowClosed;

  /// Opens every change of the cell (after this sheet has closed); `null` for a person who may not
  /// read them. Off while something is changed here: closing would lose it.
  final VoidCallback? onHistory;

  /// Opens the sheet; `null` when it was dismissed (or, with [onSave], closed after saving).
  static Future<JournalEntryResult?> show(
    BuildContext context, {
    required String studentName,
    required double maxGrade,
    required AttendanceStatus? attendance,
    int studentId = 0,
    String? subtitle,
    bool editAttendance = false,
    JournalEntrySave? onSave,
    double? grade,
    double? bonusPoints,
    String? comment,
    CommentCategory? category,
    AuditStamp? audit,
    bool heldWindowClosed = false,
    VoidCallback? onHistory,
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
        onSave: onSave,
        grade: grade,
        bonusPoints: bonusPoints,
        comment: comment,
        category: category,
        audit: audit,
        heldWindowClosed: heldWindowClosed,
        onHistory: onHistory,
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

  LessonType get _type =>
      widget.maxGrade > 10 ? LessonType.exam : LessonType.regular;

  bool get _gradeEnabled => _attendance.allowsGrade;

  @override
  void dispose() {
    _examGrade.dispose();
    _comment.dispose();
    super.dispose();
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

  JournalEntryResult _collect() => JournalEntryResult.between(
    saved: JournalEntryValues(
      attendance: widget.attendance,
      grade: widget.grade,
      bonusPoints: widget.bonusPoints,
      comment: widget.comment,
      category: widget.category,
    ),
    edited: JournalEntryValues(
      attendance: _attendance,
      grade: _grade,
      bonusPoints: _bonus,
      comment: _comment.text,
      category: _category,
    ),
    canClear: widget.onSave != null,
    editAttendance: widget.editAttendance,
  );

  Future<void> _done() async {
    if (!validateForm(_formKey)) return;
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
      refusedFormFeedback();
    }
  }

  List<Widget> _formBody() {
    return [
      if (widget.editAttendance) ...[
        StatusKeyRow(
          labeled: true,
          value: _attendance,
          onChanged: _saving ? null : _pickAttendance,
        ),
        const SizedBox(height: AppSpacing.s3),
        if (widget.heldWindowClosed) ...[
          const JournalHeldWindowNote(),
          const SizedBox(height: AppSpacing.s3),
        ],
      ],
      JournalEntryGrade(
        type: _type,
        attendance: _attendance,
        grade: _grade,
        maxGrade: widget.maxGrade,
        examController: _examGrade,
        savedGrade: widget.grade,
        enabled: _gradeEnabled && !_saving,
        onChanged: _setGrade,
        onPick: _setExam,
      ),
      const SizedBox(height: AppSpacing.s3),
      JournalBonusRow(
        value: (_bonus ?? 0).round(),
        onChanged: _gradeEnabled && !_saving
            ? (value) => setState(() => _bonus = value.toDouble())
            : null,
      ),
      const SizedBox(height: AppSpacing.s3),
      JournalEntryComment(
        controller: _comment,
        enabled: !_saving,
        category: _category,
        onTextChanged: (_) => setState(() => _error = null),
        onCategoryChanged: (value) => setState(() => _category = value),
      ),
      const SizedBox(height: AppSpacing.s3),
      JournalEntryActions(
        saves: widget.onSave != null,
        saving: _saving,
        changed: !_collect().isEmpty,
        onDone: _done,
        error: _error,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppSheetFrame(
      header: JournalEntryHeader(
        studentName: widget.studentName,
        studentId: widget.studentId,
        type: _type,
        subtitle: widget.subtitle,
        audit: widget.audit,
        onHistory: _saving || !_collect().isEmpty ? null : widget.onHistory,
      ),
      gap: AppSpacing.s3,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _formBody(),
        ),
      ),
    );
  }
}
