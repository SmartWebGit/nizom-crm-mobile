import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_list.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../support/test_app.dart';

PagedState<String> _page(
  int count, {
  int pageNumber = 1,
  int totalPages = 3,
  Object? loadMoreError,
}) => PagedState(
  items: [for (var i = 0; i < count; i++) 'Row $i'],
  pageNumber: pageNumber,
  totalPages: totalPages,
  totalRecords: count * totalPages,
  loadMoreError: loadMoreError,
);

Widget _list(
  AsyncValue<PagedState<String>> value, {
  VoidCallback? onLoadMore,
  String? placeholder,
}) => PagedListView<String>(
  value: value,
  placeholder: placeholder,
  onRefresh: () async {},
  onLoadMore: onLoadMore ?? () {},
  itemBuilder: (context, item) => SizedBox(height: 80, child: Text(item)),
);

/// `Skeletonizer` is built by a private subclass, so match by `is`, not by the exact type.
final _skeletonizer = find.byWidgetPredicate(
  (widget) => widget is Skeletonizer,
);

void main() {
  testWidgets(
    'first load: the real row as a skeleton when a placeholder is given',
    (tester) async {
      await tester.pumpWidget(
        testApp(
          _list(const AsyncLoading(), placeholder: 'Sample'),
          scaffold: false,
        ),
      );
      await tester.pump();

      expect(_skeletonizer, findsOneWidget);
      expect(find.text('Sample'), findsWidgets);
      expect(find.byType(SkeletonList), findsNothing);
    },
  );

  testWidgets('first load without a placeholder: the generic skeleton rows', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(_list(const AsyncLoading()), scaffold: false),
    );
    await tester.pump();

    expect(find.byType(SkeletonList), findsOneWidget);
    expect(_skeletonizer, findsNothing);
  });

  testWidgets('scrolling near the end asks for the next page', (tester) async {
    var asked = 0;
    await tester.pumpWidget(
      testApp(
        _list(AsyncData(_page(20)), onLoadMore: () => asked++),
        scaffold: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(asked, 0);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await tester.pumpAndSettle();

    expect(asked, greaterThan(0));
  });

  testWidgets('a failed next page shows "Retry" at the end, which asks again', (
    tester,
  ) async {
    var asked = 0;
    await tester.pumpWidget(
      testApp(
        _list(
          AsyncData(_page(3, loadMoreError: Exception('x'))),
          onLoadMore: () => asked++,
        ),
        scaffold: false,
      ),
    );
    await tester.pumpAndSettle();

    final retry = find.text(AppLocalizationsRu().retry);
    expect(retry, findsOneWidget);
    final before = asked;
    await tester.tap(retry);
    expect(asked, before + 1);
  });

  testWidgets('the last page ends without a footer', (tester) async {
    await tester.pumpWidget(
      testApp(_list(AsyncData(_page(3, pageNumber: 3))), scaffold: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Row 2'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(AppLocalizationsRu().retry), findsNothing);
  });
}
