import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentors_providers.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_activity_tab.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_details_tab.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_overview_block.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_salary_tab.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_week_tab.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_work_tab.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';

enum _MentorTab { work, week, details, salary, activity }

/// The parts of a teacher's card as folder tabs (the web keeps them in columns): the work (numbers,
/// groups, last lessons), the week, how to reach them, the pay for those who may see it, and what
/// happened lately. A group, a payment or an event opens over the card, and on the way back the
/// card asks for the fresh numbers.
class MentorCardTabs extends ConsumerStatefulWidget {
  const MentorCardTabs({super.key, required this.mentor, this.now});

  final MentorProfile mentor;

  /// Dushanbe wall clock; tests pass a fixed one.
  final DateTime? now;

  @override
  ConsumerState<MentorCardTabs> createState() => _MentorCardTabsState();
}

class _MentorCardTabsState extends ConsumerState<MentorCardTabs> {
  _MentorTab? _tab;

  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) ref.invalidate(mentorOverviewProvider(widget.mentor.id));
  }

  void _openGroup(int id) => _open('${AppRoutes.groups}/$id');

  Widget _content(_MentorTab tab) {
    final mentor = widget.mentor;
    return switch (tab) {
      _MentorTab.work => MentorOverviewBlock(
        mentorId: mentor.id,
        builder: (overview) =>
            MentorWorkTab(overview: overview, onOpenGroup: _openGroup),
      ),
      _MentorTab.week => MentorOverviewBlock(
        mentorId: mentor.id,
        builder: (overview) => MentorWeekTab(
          schedule: overview.weeklySchedule,
          now: widget.now ?? dushanbeNow(),
          onOpenGroup: _openGroup,
        ),
      ),
      _MentorTab.details => MentorDetailsTab(mentor: mentor),
      _MentorTab.salary => MentorSalaryTab(mentorId: mentor.id, onOpen: _open),
      _MentorTab.activity => MentorOverviewBlock(
        mentorId: mentor.id,
        builder: (overview) => MentorActivityTab(
          activities: overview.recentActivities,
          onOpen: _open,
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final overview = can(role, AppAction.mentorsViewDashboard);
    final tabs = [
      if (overview) ...[
        FolderTab(value: _MentorTab.work, label: l10n.profileSectionWork),
        FolderTab(value: _MentorTab.week, label: l10n.mentorTabWeek),
      ],
      FolderTab(value: _MentorTab.details, label: l10n.studentTabDetails),
      if (can(role, AppAction.salaryView))
        FolderTab(value: _MentorTab.salary, label: l10n.mentorSalaryTitle),
      if (overview)
        FolderTab(
          value: _MentorTab.activity,
          label: l10n.mentorActivitiesTitle,
        ),
    ];
    final selected = tabs.any((tab) => tab.value == _tab)
        ? _tab!
        : tabs.first.value;
    return FolderTabs<_MentorTab>.kept(
      tabs: tabs,
      selected: selected,
      onChanged: (tab) => setState(() => _tab = tab),
      builder: (tab) => Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: _content(tab),
      ),
    );
  }
}
