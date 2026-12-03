import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';

import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_chip.dart';

/// The row of lesson days, scrolling sideways. It opens already scrolled so that the chosen day
/// is on screen. Create it with a new key for a new month, so it opens scrolled again.
class JournalLessonList extends StatefulWidget {
  const JournalLessonList({
    super.key,
    required this.lessons,
    required this.selectedId,
    required this.onSelect,
  });

  final List<JournalLesson> lessons;
  final int? selectedId;
  final ValueChanged<int> onSelect;

  @override
  State<JournalLessonList> createState() => _JournalLessonListState();
}

class _JournalLessonListState extends State<JournalLessonList> {
  static const double _step = JournalLessonChip.width + AppSpacing.s2;

  late final ScrollController _controller = ScrollController(
    initialScrollOffset: _initialOffset(),
  );

  /// Puts the chosen day about the third from the left, so there are days on both sides of it.
  double _initialOffset() {
    final index = widget.lessons.indexWhere(
      (lesson) => lesson.id == widget.selectedId,
    );
    return index <= 0 ? 0 : math.max(0, (index - 2) * _step);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: JournalLessonChip.height,
      child: ListView.separated(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        itemCount: widget.lessons.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s2),
        itemBuilder: (_, index) {
          final lesson = widget.lessons[index];
          return JournalLessonChip(
            lesson: lesson,
            selected: lesson.id == widget.selectedId,
            onTap: () => widget.onSelect(lesson.id),
          );
        },
      ),
    );
  }
}
