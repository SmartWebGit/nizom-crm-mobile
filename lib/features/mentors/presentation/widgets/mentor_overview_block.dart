import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentors_providers.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// A part of a teacher's card made of their dashboard. Several tabs read the same request, so each
/// shows the same loading and the same error with "Retry".
class MentorOverviewBlock extends ConsumerWidget {
  const MentorOverviewBlock({
    super.key,
    required this.mentorId,
    required this.builder,
  });

  final int mentorId;
  final Widget Function(MentorDashboard overview) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncBlock<MentorDashboard>(
      value: ref.watch(mentorOverviewProvider(mentorId)),
      loading: const SkeletonTileList(avatar: false),
      onRetry: () => ref.invalidate(mentorOverviewProvider(mentorId)),
      data: builder,
    );
  }
}
