import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_navigation.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';

import 'journal_entry_sheet.dart';
import 'journal_grid_cell.dart';
import 'journal_grid_header_cell.dart';
import 'journal_grid_label_cell.dart';
import 'journal_grid_metrics.dart';

import 'package:nizom_crm_mobile/shared/widgets/app_snack_bar.dart';

/// The month as a table: a column of names that stays in place, and next to it the part that
/// scrolls sideways: the month's total first, then one column per lesson.
///
/// There is no vertical scroll of its own: the rows are plain children, the whole screen scrolls
/// down, and only the sideways part scrolls across (one scroll per direction, never a scroll
/// inside a scroll of the same axis).
///
/// A tap on a date opens that lesson as a day. A tap on a square opens the cell sheet: the editable
/// one saves right away, the read-only one shows the cell as text.
class JournalGridTable extends ConsumerStatefulWidget {
  const JournalGridTable({
    super.key,
    required this.groupId,
    required this.month,
    required this.grid,
  });

  final int groupId;
  final JournalMonthKey month;
  final JournalMonthGrid grid;

  @override
  ConsumerState<JournalGridTable> createState() => _JournalGridTableState();
}

class _JournalGridTableState extends ConsumerState<JournalGridTable> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealCurrentLesson());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// A month is up to a few dozen lessons wide and a phone shows three of them: open the table
  /// scrolled so the lesson the day view would open (the last one that has begun) is the last
  /// column on screen. Done once, when the table appears; a reload after a save keeps the place.
  void _revealCurrentLesson() {
    if (!mounted || !_scroll.hasClients) return;
    final lessons = widget.grid.lessons;
    final current = pickDefaultLesson(lessons);
    if (current == null) return;

    final position = _scroll.position;
    final end =
        JournalGridMetrics.totalWidth +
        (lessons.indexOf(current) + 1) * JournalGridMetrics.cellWidth;
    final target = (end - position.viewportDimension).clamp(
      0.0,
      position.maxScrollExtent,
    );
    _scroll.jumpTo(target);
  }

  Widget _row(BuildContext context, double height, Widget child) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: SizedBox(height: height, child: child),
    );
  }

  /// "Mon, 10.11.2026": which lesson a sheet is about.
  String _lessonTitle(BuildContext context, JournalLesson lesson) {
    final date = formatDate(lesson.date);
    final weekday = lesson.weekday?.shortLabel(context.l10n);
    return weekday == null ? date : '$weekday, $date';
  }

  String _cellLabel(
    BuildContext context,
    JournalGridStudent student,
    JournalLesson lesson,
    JournalCell? cell,
  ) {
    final l10n = context.l10n;
    final status = cell?.attendance?.label(l10n) ?? l10n.journalNotMarked;
    final grade = cell?.grade;
    return [
      student.name,
      _lessonTitle(context, lesson),
      status,
      if (grade != null) formatScore(grade),
    ].join(', ');
  }

  /// What a tap on a square does, or `null` when it does nothing: an editable cell always opens;
  /// one that cannot be changed opens only when there is something to read in it.
  VoidCallback? _tapOf(
    JournalGridStudent student,
    JournalLesson lesson,
    JournalCell? cell, {
    required bool editable,
  }) {
    if (cell == null || cell.entryId == 0) return null;
    if (!editable && cell.attendance == null && !cell.hasComment) return null;
    return () => _openCell(student, lesson, cell, editable: editable);
  }

  Future<void> _openCell(
    JournalGridStudent student,
    JournalLesson lesson,
    JournalCell cell, {
    required bool editable,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(journalActionsProvider);
    final month = widget.month;

    final saved = await JournalEntrySheet.show(
      context,
      studentName: student.name,
      subtitle: _lessonTitle(context, lesson),
      maxGrade: lesson.type.maxGrade,
      attendance: cell.attendance,
      editAttendance: editable,
      readOnly: !editable,
      onSave: editable
          ? (result) => actions.saveEntry(
              month,
              JournalEntryUpdate(
                entryId: cell.entryId,
                grade: result.grade,
                bonusPoints: result.bonusPoints,
                attendance: result.attendance,
                comment: result.comment,
                category: result.category,
              ),
            )
          : null,
      grade: cell.grade,
      bonusPoints: cell.bonusPoints,
      comment: cell.comment,
      category: cell.category,
      audit: cell.attendance == null ? null : cell.audit,
    );
    if (saved != null) {
      messenger.showSuccess(l10n.journalSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final grid = widget.grid;
    final nav = ref.read(journalNavProvider(widget.groupId).notifier);

    // The role and the subscription are the same for every lesson, the lesson itself decides the rest.
    final editable = {
      for (final lesson in grid.lessons)
        lesson.id: isLessonEditable(
          ref,
          canEdit: lesson.canEdit,
          isInFuture: lesson.isInFuture,
        ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            _row(context, JournalGridMetrics.headerHeight, const SizedBox()),
            for (final student in grid.students)
              _row(
                context,
                JournalGridMetrics.rowHeight,
                JournalGridLabelCell(
                  text: formatShortName(student.name),
                  width: JournalGridMetrics.nameWidth,
                  kind: JournalGridLabelKind.name,
                ),
              ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row(
                  context,
                  JournalGridMetrics.headerHeight,
                  Row(
                    children: [
                      JournalGridLabelCell(
                        text: l10n.journalTotal,
                        width: JournalGridMetrics.totalWidth,
                        kind: JournalGridLabelKind.caption,
                      ),
                      for (final lesson in grid.lessons)
                        JournalGridHeaderCell(
                          key: ValueKey(lesson.id),
                          lesson: lesson,
                          onTap: () => nav.openLesson(lesson.id),
                        ),
                    ],
                  ),
                ),
                for (final student in grid.students)
                  _row(
                    context,
                    JournalGridMetrics.rowHeight,
                    Row(
                      children: [
                        JournalGridLabelCell(
                          text: formatScore(student.totalPoints),
                          width: JournalGridMetrics.totalWidth,
                          kind: JournalGridLabelKind.total,
                        ),
                        for (final lesson in grid.lessons)
                          JournalGridCell(
                            key: ValueKey((student.studentId, lesson.id)),
                            cell: student.cells[lesson.id],
                            showUnmarked: !lesson.isInFuture,
                            semanticLabel: _cellLabel(
                              context,
                              student,
                              lesson,
                              student.cells[lesson.id],
                            ),
                            onTap: _tapOf(
                              student,
                              lesson,
                              student.cells[lesson.id],
                              editable: editable[lesson.id] ?? false,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
