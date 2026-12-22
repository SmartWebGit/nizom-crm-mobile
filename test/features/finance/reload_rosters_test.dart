import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/money_moved.dart';

void main() {
  test('money moved: both lists of a cohort are read again', () async {
    var active = 0;
    var left = 0;
    final reload = Provider<void Function()>(
      (ref) =>
          () => reloadRosters(ref),
    );
    final container = ProviderContainer(
      overrides: [
        cohortStudentsProvider(1).overrideWith((ref) async {
          active++;
          return <CohortStudent>[];
        }),
        cohortLeftStudentsProvider(1).overrideWith((ref) async {
          left++;
          return <CohortStudent>[];
        }),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(cohortStudentsProvider(1), (_, _) {})
      ..listen(cohortLeftStudentsProvider(1), (_, _) {});
    await container.pump();

    container.read(reload)();
    await container.pump();

    expect((active, left), (2, 2));
  });
}
