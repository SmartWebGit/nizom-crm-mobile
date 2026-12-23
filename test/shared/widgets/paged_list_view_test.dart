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

  group('header', () {
    Widget under(AsyncValue<PagedState<String>> value) => PagedListView<String>(
      value: value,
      placeholder: 'Sample',
      header: const SizedBox(height: 300, child: Text('Total')),
      emptyMessage: 'Nothing',
      onRefresh: () async {},
      onLoadMore: () {},
      itemBuilder: (context, item) => SizedBox(height: 80, child: Text(item)),
    );

    testWidgets('stands above every state of the list', (tester) async {
      for (final (value, text) in [
        (const AsyncLoading<PagedState<String>>(), 'Sample'),
        (AsyncData(_page(0, totalPages: 1)), 'Nothing'),
        (AsyncData(_page(20)), 'Row 0'),
        (
          AsyncError<PagedState<String>>(Exception('x'), StackTrace.empty),
          AppLocalizationsRu().retry,
        ),
      ]) {
        await tester.pumpWidget(testApp(under(value), scaffold: false));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Total'), findsOneWidget, reason: text);
        expect(find.text(text), findsWidgets, reason: text);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('scrolls away with the rows', (tester) async {
      await tester.pumpWidget(
        testApp(under(AsyncData(_page(20))), scaffold: false),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.text('Total'), findsNothing);
      expect(find.text('Row 10'), findsOneWidget);
    });
  });

  group('rows coming and going (itemKey)', () {
    PagedState<String> rows(List<String> items) => PagedState(
      items: items,
      pageNumber: 1,
      totalPages: 1,
      totalRecords: items.length,
    );

    Widget keyed(List<String> items) => PagedListView<String>(
      value: AsyncData(rows(items)),
      itemKey: (item) => item,
      onRefresh: () async {},
      onLoadMore: () {},
      itemBuilder: (context, item) => SizedBox(height: 80, child: Text(item)),
    );

    // The first row is above the second: its top edge tells how far the rows moved.
    double top(WidgetTester tester, String text) =>
        tester.getTopLeft(find.text(text)).dy;

    testWidgets('a deleted row closes smoothly, the rows under it follow', (
      tester,
    ) async {
      await tester.pumpWidget(testApp(keyed(['a', 'b', 'c']), scaffold: false));
      await tester.pumpAndSettle();
      final cBefore = top(tester, 'c');

      await tester.pumpWidget(testApp(keyed(['a', 'c']), scaffold: false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      // Still there, fading, and "c" has not jumped the whole way yet.
      expect(find.text('b'), findsOneWidget);
      expect(top(tester, 'c'), lessThan(cBefore));
      expect(top(tester, 'c'), greaterThan(cBefore - 92));

      await tester.pumpAndSettle();
      expect(find.text('b'), findsNothing);
      expect(top(tester, 'c'), cBefore - 92);
    });

    testWidgets('a row put in the middle grows in', (tester) async {
      await tester.pumpWidget(testApp(keyed(['a', 'c']), scaffold: false));
      await tester.pumpAndSettle();
      final cBefore = top(tester, 'c');

      await tester.pumpWidget(testApp(keyed(['a', 'b', 'c']), scaffold: false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      expect(find.text('b'), findsOneWidget);
      expect(top(tester, 'c'), greaterThan(cBefore));
      expect(top(tester, 'c'), lessThan(cBefore + 92));

      await tester.pumpAndSettle();
      expect(top(tester, 'c'), cBefore + 92);
    });

    testWidgets('a next page is not animated, and nor is a new filter', (
      tester,
    ) async {
      await tester.pumpWidget(testApp(keyed(['a', 'b']), scaffold: false));
      await tester.pumpAndSettle();
      final bBefore = top(tester, 'b');

      await tester.pumpWidget(
        testApp(keyed(['a', 'b', 'c', 'd']), scaffold: false),
      );
      await tester.pump();
      expect(top(tester, 'b'), bBefore);
      expect(top(tester, 'd'), top(tester, 'c') + 92);

      // Nothing of the old list is left: swapped at once, no closing rows.
      await tester.pumpWidget(testApp(keyed(['x', 'y']), scaffold: false));
      await tester.pump();
      expect(find.text('a'), findsNothing);
      expect(find.text('x'), findsOneWidget);
    });

    testWidgets('without itemKey a deleted row goes at once', (tester) async {
      Widget plain(List<String> items) => PagedListView<String>(
        value: AsyncData(rows(items)),
        onRefresh: () async {},
        onLoadMore: () {},
        itemBuilder: (context, item) => SizedBox(height: 80, child: Text(item)),
      );
      await tester.pumpWidget(testApp(plain(['a', 'b', 'c']), scaffold: false));
      await tester.pumpAndSettle();

      await tester.pumpWidget(testApp(plain(['a', 'c']), scaffold: false));
      await tester.pump();
      expect(find.text('b'), findsNothing);
    });

    testWidgets('rows keep their state when the rows above them go', (
      tester,
    ) async {
      var built = 0;
      Widget stateful(List<String> items) => PagedListView<String>(
        value: AsyncData(rows(items)),
        itemKey: (item) => item,
        onRefresh: () async {},
        onLoadMore: () {},
        itemBuilder: (context, item) => _Counted(item, onInit: () => built++),
      );
      await tester.pumpWidget(
        testApp(stateful(['a', 'b', 'c']), scaffold: false),
      );
      await tester.pumpAndSettle();
      expect(built, 3);

      await tester.pumpWidget(testApp(stateful(['b', 'c']), scaffold: false));
      await tester.pumpAndSettle();
      expect(find.text('a'), findsNothing);
      // "b" and "c" moved up one place, they were not built again.
      expect(built, 3);
    });

    testWidgets('two rows deleted one after the other close in place', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(keyed(['a', 'b', 'c', 'd']), scaffold: false),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(testApp(keyed(['a', 'b', 'd']), scaffold: false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      await tester.pumpWidget(testApp(keyed(['a', 'd']), scaffold: false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));

      final order = ['a', 'b', 'c', 'd'].map((t) => top(tester, t)).toList();
      expect(order, [...order]..sort());
      await tester.pumpAndSettle();
      expect(find.text('b'), findsNothing);
      expect(find.text('c'), findsNothing);
    });

    testWidgets('a row keeps the full width of the list while it grows', (
      tester,
    ) async {
      Widget framed(List<String> items) => PagedListView<String>(
        value: AsyncData(rows(items)),
        itemKey: (item) => item,
        onRefresh: () async {},
        onLoadMore: () {},
        itemBuilder: (context, item) => Container(
          height: 80,
          decoration: BoxDecoration(border: Border.all()),
          child: Text(item),
        ),
      );
      await tester.pumpWidget(testApp(framed(['a', 'c']), scaffold: false));
      await tester.pumpAndSettle();
      final width = tester.getSize(find.byType(Container).first).width;

      await tester.pumpWidget(
        testApp(framed(['a', 'b', 'c']), scaffold: false),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      for (final box in tester.widgetList<Container>(find.byType(Container))) {
        expect(tester.getSize(find.byWidget(box)).width, width);
      }
    });
  });
}

/// A row that counts how many times its state was created.
class _Counted extends StatefulWidget {
  const _Counted(this.text, {required this.onInit});

  final String text;
  final VoidCallback onInit;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 80, child: Text(widget.text));
}
