import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_filter_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(groupsFilterProvider, (_, _) {});
  });

  GroupsFilter filter() => container.read(groupsFilterProvider);
  GroupsFilterController controller() =>
      container.read(groupsFilterProvider.notifier);

  test('starts on active groups with no search and no course', () {
    expect(filter().status, GroupStatus.active);
    expect(filter().search, isEmpty);
    expect(filter().courseId, isNull);
  });

  test('each setter changes its own field and keeps the others', () {
    controller()
      ..setSearch('eng')
      ..setCourse(7)
      ..setMentor(17)
      ..setStatus(GroupStatus.completed);

    expect(filter().search, 'eng');
    expect(filter().courseId, 7);
    expect(filter().mentorId, 17);
    expect(filter().status, GroupStatus.completed);
  });

  test('"All" sets the status and the course back to null', () {
    controller()
      ..setSearch('eng')
      ..setCourse(7)
      ..setStatus(null)
      ..setCourse(null);

    expect(filter().status, isNull);
    expect(filter().courseId, isNull);
    expect(filter().search, 'eng');
  });
}
