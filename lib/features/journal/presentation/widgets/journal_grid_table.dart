import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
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
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_columns.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_metrics.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_names.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_swipe_hint.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// The month as a table (DESIGN.md, "Журнал · месяц"): a white card with a column of students that
/// stays in place, and next to it the part that scrolls sideways: one column per lesson and the
/// month's total at the end.
///
/// There is no vertical scroll of its own: the rows are plain children, the whole screen scrolls
/// down, and only the sideways part scrolls across (one scroll per direction, never a scroll
/// inside a scroll of the same axis).
///
/// A tap on a date opens that lesson as a day. A tap on a plate opens the cell sheet: the editable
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

  /// Whether there are columns to the right of what is on screen: shows "swipe ›".
  final ValueNotifier<bool> _more = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateHint);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _revealCurrentLesson();
      _updateHint();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _more.dispose();
    super.dispose();
  }

  void _updateHint() {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    _more.value = position.pixels < position.maxScrollExtent - 1;
  }

  static double _widthOf(JournalLesson lesson) => lesson.type == LessonType.exam
      ? JournalGridMetrics.examWidth
      : JournalGridMetrics.cellWidth;

  /// A month is up to a few dozen lessons wide and a phone shows three of them: open the table
  /// scrolled so the lesson the day view would open (the last one that has begun) is the last
  /// column on screen. Done once, when the table appears; a reload after a save keeps the place.
  void _revealCurrentLesson() {
    if (!mounted || !_scroll.hasClients) return;
    final lessons = widget.grid.lessons;
    final current = pickDefaultLesson(lessons);
    if (current == null) return;

    final position = _scroll.position;
    final end = lessons
        .take(lessons.indexOf(current) + 1)
        .fold<double>(0, (sum, lesson) => sum + _widthOf(lesson));
    final target = (end - position.viewportDimension).clamp(
      0.0,
      position.maxScrollExtent,
    );
    _scroll.jumpTo(target);
  }

  /// "Mon, 10 Nov": which lesson a sheet is about.
  String _lessonTitle(BuildContext context, JournalLesson lesson) =>
      formatLessonDay(context.l10n, lesson.date, lesson.weekday) ??
      context.l10n.notSpecified;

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
    required bool private,
  }) {
    if (cell == null || cell.entryId == 0 || private) return null;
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
    // Read before the save: the table loads again with it.
    final isLast = widget.grid.isLastUnmarked(
      lessonId: lesson.id,
      studentId: student.studentId,
    );

    final saved = await JournalEntrySheet.show(
      context,
      studentName: student.name,
      studentId: student.studentId,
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
      messenger.showSuccess(
        l10n.journalSaved,
        event: isLast && saved.attendance != null
            ? ToastEvent.lessonDone
            : ToastEvent.saved,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final grid = widget.grid;
    final nav = ref.read(journalNavProvider(widget.groupId).notifier);
    final layer = ref.watch(journalMonthLayerProvider(widget.groupId));
    // A bigger system text makes the rows taller instead of cutting the words.
    final scale = math.max(1.0, MediaQuery.textScalerOf(context).scale(1));
    final headerHeight = JournalGridMetrics.headerHeight * scale;
    final rowHeight = JournalGridMetrics.rowHeight * scale;

    // A student sees the class's marks, but opens only their own cells: the mentor's comment about
    // a classmate is not theirs.
    final viewer = isJournalViewer(ref);
    final ownId = viewer ? ref.watch(selfStudentIdProvider) : null;

    // The role and the subscription are the same for every lesson, the lesson itself decides the rest.
    final editable = {
      for (final lesson in grid.lessons)
        lesson.id: isLessonEditable(
          ref,
          canEdit: lesson.canEdit,
          isInFuture: lesson.isInFuture,
        ),
    };

    /// Today's column is blue, an exam's one is violet.
    Color? tintOf(JournalLesson lesson) => isDushanbeToday(lesson.date)
        ? colors.tinted(colors.primaryFill)
        : lesson.type == LessonType.exam
        ? colors.tinted(colors.exam.foreground)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: theme.colorScheme.outlineVariant,
                      width: AppSizes.border,
                    ),
                  ),
                ),
                child: JournalGridNames(
                  students: grid.students,
                  headerHeight: headerHeight,
                  rowHeight: rowHeight,
                  ownId: ownId,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  child: JournalGridColumns(
                    grid: grid,
                    layer: layer,
                    headerHeight: headerHeight,
                    rowHeight: rowHeight,
                    tintOf: tintOf,
                    labelOf: (student, lesson, cell) =>
                        _cellLabel(context, student, lesson, cell),
                    tapOf: (student, lesson, cell) => _tapOf(
                      student,
                      lesson,
                      cell,
                      editable: editable[lesson.id] ?? false,
                      private: viewer && student.studentId != ownId,
                    ),
                    onOpenLesson: nav.openLesson,
                    viewer: viewer,
                    ownId: ownId,
                  ),
                ),
              ),
            ],
          ),
        ),
        JournalGridSwipeHint(more: _more),
      ],
    );
  }
}
