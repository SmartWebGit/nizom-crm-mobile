import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_slot.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/providers/classrooms_providers.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/widgets/classroom_day_slots.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/widgets/classroom_more_button.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_facts_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A classroom's card: the name (and "Closed for new groups"), the seats, what is in it and the
/// branch, and its day with "‹ day ›": which groups take the room and when it is free. "⋯" edits
/// and deletes.
class ClassroomScreen extends ConsumerWidget {
  const ClassroomScreen({super.key, required this.classroomId});

  final int classroomId;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(classroomSlotsProvider(classroomId));
    try {
      final _ = await ref.refresh(classroomDetailProvider(classroomId).future);
    } on Object {
      // The screen shows the error with "Retry"; the pull gesture just ends.
    }
  }

  List<PersonFact> _facts(AppLocalizations l10n, Classroom classroom) {
    final capacity = classroom.capacity;
    return [
      (
        icon: LucideIcons.armchair,
        label: l10n.classroomsFieldCapacity,
        value: capacity == null ? null : l10n.classroomsSeats(capacity),
      ),
      (
        icon: LucideIcons.fileText,
        label: l10n.classroomsFieldDescription,
        value: classroom.description,
      ),
      (
        icon: LucideIcons.building2,
        label: l10n.fieldCenter,
        value: classroom.centerName,
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (classroomId <= 0) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          leadingWidth: AppBackButton.width,
          title: Text(l10n.classroomsCardTitle),
        ),
        body: EmptyState(message: l10n.errorNotFound),
      );
    }
    final theme = Theme.of(context);
    const sectionGap = SizedBox(height: AppSpacing.s4);
    const gap = SizedBox(height: AppSpacing.s2);
    final detail = ref.watch(classroomDetailProvider(classroomId));
    final classroom = detail.value;
    final day = ref.watch(classroomDayProvider);
    final dayController = ref.read(classroomDayProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.classroomsCardTitle),
        actions: [
          if (classroom != null && ClassroomMoreButton.visibleFor(ref))
            ClassroomMoreButton(classroom: classroom),
        ],
      ),
      body: AsyncValueView<Classroom>(
        value: detail,
        onRetry: () => ref.invalidate(classroomDetailProvider(classroomId)),
        loading: ListView(
          padding: context.screenPadding,
          children: const [
            ProfileBlockSkeleton(lines: 2),
            SizedBox(height: AppSpacing.s4),
            ProfileBlockSkeleton(lines: 3),
          ],
        ),
        data: (classroom) => AppRefresh(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.screenPadding,
            children: [
              Text(classroom.name, style: theme.textTheme.headlineSmall),
              if (!classroom.isActive) ...[
                gap,
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StatusBadge(label: l10n.classroomsInactiveHint),
                ),
              ],
              sectionGap,
              PersonFactsCard(facts: _facts(l10n, classroom)),
              sectionGap,
              SectionDivider(label: l10n.classroomsDaySchedule),
              gap,
              AppPeriodStepper.day(
                value: day,
                onChanged: dayController.pick,
                future: true,
              ),
              gap,
              AsyncBlock<List<ClassroomSlot>>(
                value: ref.watch(classroomSlotsProvider(classroomId)),
                onRetry: () =>
                    ref.invalidate(classroomSlotsProvider(classroomId)),
                isEmpty: (slots) => slots.isEmpty,
                emptyMessage: l10n.classroomsDayEmpty,
                emptyIcon: LucideIcons.calendarCheck,
                skipLoadingOnRefresh: false,
                loading: const SkeletonTileList(avatar: false),
                data: (slots) => ClassroomDaySlots(slots: slots),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
