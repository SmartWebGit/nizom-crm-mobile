import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/count_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key_row.dart';

Widget _wrap(Widget child, {ThemeData? theme, bool host = false}) {
  final app = MaterialApp(
    theme: theme ?? AppTheme.light,
    locale: const Locale('ru'),
    localizationsDelegates: AppLocales.delegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: host ? (context, child) => AppToastHost(child: child!) : null,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  );
  return app;
}

void main() {
  group('AppTile', () {
    testWidgets(
      'normal row: card face, border and edge; chevron when it opens',
      (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          _wrap(AppTile(title: 'Английский B1', onTap: () => taps++)),
        );
        final pressable = tester.widget<EdgePressable>(
          find.byType(EdgePressable),
        );
        expect(pressable.face, AppColors.light.card);
        expect(pressable.border, AppColors.light.border);
        expect(pressable.edgeHeight, AppSizes.edgeTile);
        expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);

        await tester.tap(find.text('Английский B1'));
        await tester.pumpAndSettle();
        expect(taps, 1);
      },
    );

    testWidgets('states paint the row: selected, attention, problem', (
      tester,
    ) async {
      for (final state in TileState.values) {
        await tester.pumpWidget(_wrap(AppTile(title: 'Row', state: state)));
        final pressable = tester.widget<EdgePressable>(
          find.byType(EdgePressable),
        );
        expect(pressable.face, AppColors.light.tile(state).fill);
      }
      // A row without an action has no chevron.
      expect(find.byIcon(LucideIcons.chevronRight), findsNothing);
    });
  });

  group('StatusKeyRow', () {
    testWidgets('four keys, the chosen one filled, a tap reports the status', (
      tester,
    ) async {
      AttendanceStatus? picked;
      await tester.pumpWidget(
        _wrap(
          StatusKeyRow(
            value: AttendanceStatus.present,
            onChanged: (status) => picked = status,
          ),
        ),
      );
      final keys = tester.widgetList<StatusKey>(find.byType(StatusKey));
      expect(keys, hasLength(4));
      expect(
        keys.where((key) => key.selected).single.status,
        AttendanceStatus.present,
      );

      await tester.tap(find.bySemanticsLabel('Опоздал'));
      await tester.pumpAndSettle();
      expect(picked, AttendanceStatus.late);
    });

    testWidgets('late key carries a dark icon on amber (contrast)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          StatusKey(
            status: AttendanceStatus.late,
            selected: true,
            onTap: () {},
          ),
        ),
      );
      final icon = tester.widget<Icon>(find.byIcon(LucideIcons.clock));
      expect(icon.color, AppColors.light.onWarning);
    });
  });

  testWidgets('AppStepper steps and stops at the ends', (tester) async {
    var value = 9;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _wrap(
          AppStepper(
            value: value,
            max: 10,
            onChanged: (next) => setState(() => value = next),
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Больше'));
    await tester.pumpAndSettle();
    expect(value, 10);
    await tester.tap(find.bySemanticsLabel('Больше'));
    await tester.pumpAndSettle();
    expect(value, 10);
    await tester.tap(find.bySemanticsLabel('Меньше'));
    await tester.pumpAndSettle();
    expect(value, 9);
  });

  testWidgets('FolderTabs switches the card under the tabs', (tester) async {
    var selected = 'a';
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _wrap(
          SizedBox(
            width: 360,
            child: FolderTabs<String>(
              tabs: const [
                FolderTab(value: 'a', label: 'Все'),
                FolderTab(value: 'b', label: 'Непрочитанные', count: 2),
              ],
              selected: selected,
              onChanged: (value) => setState(() => selected = value),
              child: Text('content $selected'),
            ),
          ),
        ),
      ),
    );
    expect(find.text('content a'), findsOneWidget);
    expect(find.byType(CountBadge), findsOneWidget);
    await tester.tap(find.text('Непрочитанные'));
    await tester.pumpAndSettle();
    expect(find.text('content b'), findsOneWidget);
  });

  testWidgets('FolderTabs.kept leaves an opened tab as it was', (tester) async {
    var selected = 'a';
    var tabs = const [
      FolderTab(value: 'a', label: 'Данные'),
      FolderTab(value: 'b', label: 'Оплата'),
      FolderTab(value: 'c', label: 'SMS'),
    ];
    final built = <String>{};
    late StateSetter rebuild;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          rebuild = setState;
          return _wrap(
            SizedBox(
              width: 360,
              child: FolderTabs<String>.kept(
                tabs: tabs,
                selected: selected,
                onChanged: (value) => setState(() => selected = value),
                builder: (tab) {
                  built.add(tab);
                  return _Unfolding(name: tab);
                },
              ),
            ),
          );
        },
      ),
    );
    // Only the open tab is built, and it is there at once.
    expect(built, {'a'});
    await tester.tap(find.text('a: more'));
    await tester.pump();
    expect(find.text('a: unfolded'), findsOneWidget);

    await tester.tap(find.text('Оплата'));
    await tester.pumpAndSettle();
    expect(built, {'a', 'b'});
    expect(find.text('b: more'), findsOneWidget);
    expect(find.text('a: unfolded'), findsNothing);

    await tester.tap(find.text('Данные'));
    await tester.pumpAndSettle();
    expect(find.text('a: unfolded'), findsOneWidget);
    expect(
      find.text('b: more', skipOffstage: false),
      findsOneWidget,
      reason: 'the tab left behind waits mounted',
    );

    // A tab that is gone takes its panel with it.
    rebuild(() => tabs = [tabs.first, tabs.last]);
    await tester.pumpAndSettle();
    expect(find.text('b: more', skipOffstage: false), findsNothing);
  });

  group('small parts', () {
    testWidgets('StatusBadge uses the soft plate of its tone', (tester) async {
      await tester.pumpWidget(
        _wrap(const StatusBadge(label: 'Выплачено', tone: StatusTone.success)),
      );
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(StatusBadge),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (box.decoration! as BoxDecoration).color,
        AppColors.light.successSoft,
      );
    });

    testWidgets(
      'InitialsAvatar: two letters, the same colors for the same id',
      (tester) async {
        await tester.pumpWidget(
          _wrap(const InitialsAvatar(name: 'Нигина Алиева', id: 6)),
        );
        expect(find.text('НА'), findsOneWidget);
        expect(InitialsAvatar.initialsOf('  қосимова   зарина '), 'ҚЗ');
        expect(AppColors.light.avatar(6), AppColors.light.avatar(11));
      },
    );

    testWidgets('CountBadge hides zero and caps at 99+', (tester) async {
      await tester.pumpWidget(_wrap(const CountBadge(count: 0)));
      expect(find.byType(Text), findsNothing);
      await tester.pumpWidget(_wrap(const CountBadge(count: 120)));
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('AppIconButton is announced by its tooltip and shows a badge', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          AppIconButton(
            icon: LucideIcons.bell,
            tooltip: 'Уведомления',
            badge: 2,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.text('2'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Уведомления'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('AppIconButton spins while it is busy and takes no tap', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          AppIconButton(
            icon: LucideIcons.download,
            tooltip: 'Скачать',
            loading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(LucideIcons.download), findsNothing);
      await tester.tap(find.bySemanticsLabel('Скачать'));
      await tester.pump(const Duration(seconds: 1));
      expect(taps, 0);
    });

    testWidgets('EmptyState shows the hint and the outline action', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          EmptyState(
            message: 'Сегодня уроков нет',
            hint: 'Следующий — завтра',
            actionLabel: 'Открыть расписание',
            onAction: () => taps++,
          ),
        ),
      );
      expect(find.text('Следующий — завтра'), findsOneWidget);
      await tester.tap(find.text('Открыть расписание'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('AppToast', () {
    testWidgets('appears above the finger and goes away by itself', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => SizedBox(
              width: 200,
              height: 400,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TextButton(
                  onPressed: () =>
                      ScaffoldMessenger.of(context).showSuccess('Сохранено'),
                  child: const Text('save'),
                ),
              ),
            ),
          ),
          host: true,
        ),
      );
      final finger = tester.getCenter(find.text('save'));
      await tester.tap(find.text('save'));
      await tester.pump(AppMotion.toastIn);

      expect(find.text('Сохранено'), findsOneWidget);
      expect(find.byIcon(LucideIcons.circleCheck), findsOneWidget);
      expect(
        tester.getBottomLeft(find.text('Сохранено')).dy,
        lessThan(finger.dy),
      );

      await tester.pump(AppMotion.toastHold + AppMotion.toastOut);
      await tester.pumpAndSettle();
      expect(find.text('Сохранено'), findsNothing);
    });

    testWidgets('a new toast replaces the old one', (tester) async {
      await tester.pumpWidget(_wrap(const SizedBox.shrink(), host: true));
      AppToast.show('First');
      await tester.pump(AppMotion.toastIn);
      AppToast.show('Second', kind: AppTone.error);
      await tester.pump(AppMotion.toastIn);
      expect(find.text('First'), findsNothing);
      expect(find.text('Second'), findsOneWidget);
      await tester.pump(AppMotion.toastHold + AppMotion.toastOut);
      await tester.pumpAndSettle();
    });
  });
}

/// A panel with a state of its own: a tap unfolds it.
class _Unfolding extends StatefulWidget {
  const _Unfolding({required this.name});

  final String name;

  @override
  State<_Unfolding> createState() => _UnfoldingState();
}

class _UnfoldingState extends State<_Unfolding> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => _open = true),
    child: Text(_open ? '${widget.name}: unfolded' : '${widget.name}: more'),
  );
}
