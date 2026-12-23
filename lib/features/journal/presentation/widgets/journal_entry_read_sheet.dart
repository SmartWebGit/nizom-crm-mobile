import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_header.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_read_view.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// The sheet of a cell the person cannot change: who and which lesson on top, the cell as text
/// under it. The one with fields is `JournalEntrySheet`.
class JournalEntryReadSheet extends StatelessWidget {
  const JournalEntryReadSheet({
    super.key,
    required this.studentName,
    required this.type,
    required this.attendance,
    this.studentId = 0,
    this.subtitle,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
    this.audit,
    this.onHistory,
  });

  final String studentName;
  final LessonType type;

  /// `null`: not marked yet.
  final AttendanceStatus? attendance;

  /// Picks the color of the avatar. Never shown.
  final int studentId;

  /// Under the name: which lesson this is.
  final String? subtitle;
  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;
  final AuditStamp? audit;

  /// Opens every change of the cell (after this sheet has closed); `null` for a person who may not
  /// read them.
  final VoidCallback? onHistory;

  Future<void> open(BuildContext context) =>
      showAppSheet<void>(context, builder: (_) => this);

  @override
  Widget build(BuildContext context) => AppSheetFrame(
    header: JournalEntryHeader(
      studentName: studentName,
      studentId: studentId,
      type: type,
      subtitle: subtitle,
      audit: audit,
      onHistory: onHistory,
    ),
    gap: AppSpacing.s3,
    child: JournalEntryReadView(
      attendance: attendance,
      grade: grade,
      bonusPoints: bonusPoints,
      comment: comment,
      category: category,
    ),
  );
}
