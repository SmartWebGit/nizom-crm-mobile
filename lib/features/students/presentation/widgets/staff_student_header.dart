import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_header.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';

/// The top of the staff's student card: the photo (or the initials), the name, since when the
/// student studies and the status. The phones stand on their own card below.
class StaffStudentHeader extends ConsumerWidget {
  const StaffStudentHeader({super.key, required this.student});

  final StudentProfileDetail student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final since = ref
        .watch(studentStudySummaryProvider(student.id))
        .value
        ?.studyingSince;
    return PersonHeader(
      id: student.id,
      name: student.fullName,
      imageUrl: student.imageUrl,
      status: student.activeStatus,
      caption: since == null
          ? null
          : context.l10n.studentStudyingSinceDate(formatDate(since)),
    );
  }
}
