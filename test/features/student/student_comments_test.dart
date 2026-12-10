import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_comments_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';

import '../../support/fake_http_adapter.dart';

/// Page [page] of two of the comments, as `students.md` §9 sends them.
Map<String, Object?> _page(int page) => {
  'statusCode': 200,
  'data': [
    {
      'id': 10 - page,
      'groupId': 12,
      'groupName': 'Руси 01',
      'comment': 'Комментарий $page',
      'commentCategory': 1,
      'entryDate': '2026-10-2${page}T00:00:00Z',
      'commentAuthorName': 'Иванов Иван',
    },
  ],
  'pageNumber': page,
  'pageSize': 20,
  'totalPages': 2,
  'totalRecords': 2,
};

void main() {
  test('every comment of the student comes page by page', () async {
    final adapter = FakeHttpAdapter((options) async {
      final page = options.queryParameters['pageNumber'] as int;
      return jsonBody(_page(page));
    });
    final container = ProviderContainer(
      overrides: [
        selfStudentIdProvider.overrideWithValue(52),
        userRepositoryProvider.overrideWithValue(
          UserRepository(fakeDio(adapter)),
        ),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(studentAllCommentsProvider, (_, _) {});
    addTearDown(sub.close);

    final first = await container.read(studentAllCommentsProvider.future);
    expect(adapter.requests.single.path, '/Journal/student/52/comments');
    expect(first.items.map((comment) => comment.comment), ['Комментарий 1']);
    expect(first.hasNextPage, isTrue);

    await container.read(studentAllCommentsProvider.notifier).loadMore();
    final all = container.read(studentAllCommentsProvider).requireValue;
    expect(adapter.requests.last.queryParameters['pageNumber'], 2);
    expect(all.items.map((comment) => comment.comment), [
      'Комментарий 1',
      'Комментарий 2',
    ]);
    expect(all.hasNextPage, isFalse);
  });

  test('no comments and no request without a student', () async {
    final adapter = FakeHttpAdapter.json(_page(1));
    final container = ProviderContainer(
      overrides: [
        selfStudentIdProvider.overrideWithValue(null),
        userRepositoryProvider.overrideWithValue(
          UserRepository(fakeDio(adapter)),
        ),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(studentAllCommentsProvider, (_, _) {});
    addTearDown(sub.close);

    final state = await container.read(studentAllCommentsProvider.future);
    expect(state.items, isEmpty);
    expect(adapter.requests, isEmpty);
  });
}
