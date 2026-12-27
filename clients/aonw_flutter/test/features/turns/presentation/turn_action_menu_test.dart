import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'turn_action_button_fixture.dart';

void main() {
  testWidgets(
    'a deadline takes precedence over contact in the menu and tooltip',
    (tester) async {
      const targets = [
        PendingUnitTurnActionView(
          unitId: 'preview-commander',
          coordinate: (col: 0, row: 0),
          withdrawalDue: 9,
          seesForeignUnit: true,
        ),
        PendingUnitTurnActionView(
          unitId: 'guard',
          coordinate: (col: 1, row: 0),
          seesForeignUnit: true,
        ),
      ];
      final selected = <PendingTurnActionView>[];
      await tester.pumpWidget(
        turnActionButtonTestApp(
          locale: const Locale('pl'),
          targets: targets,
          currentActionIndex: -1,
          onPrimary: () => fail('Selecting a target must not end the turn.'),
          onSelect: selected.add,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip(RegExp('Wycofanie do tury 9')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('turn-action-menu')));
      await tester.pumpAndSettle();
      expect(find.text('Wycofanie do tury 9'), findsOneWidget);
      expect(find.text('Obca jednostka w zasięgu wzroku'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey(('turn-action-menu-item', 0))),
      );
      await tester.pumpAndSettle();
      expect(selected, [targets.first]);
    },
  );

  testWidgets('removing the command discards a selection from its open menu', (
    tester,
  ) async {
    final visible = ValueNotifier(true);
    addTearDown(visible.dispose);
    final selected = <PendingTurnActionView>[];
    await tester.pumpWidget(
      turnActionButtonTestApp(
        onPrimary: () => fail('Stale menu must not activate the command.'),
        onSelect: selected.add,
        commandWrapper: (command) => ValueListenableBuilder<bool>(
          valueListenable: visible,
          builder: (_, show, _) => show ? command : const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('turn-action-menu')));
    await tester.pumpAndSettle();
    visible.value = false;
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('end-turn')), findsNothing);
    final item = find.byKey(const ValueKey(('turn-action-menu-item', 1)));
    expect(item, findsOneWidget);
    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(selected, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('split command selects a specific engine target from its menu', (
    tester,
  ) async {
    var primaryCalls = 0;
    final selected = <PendingTurnActionView>[];
    await tester.pumpWidget(
      turnActionButtonTestApp(
        onPrimary: () => primaryCalls++,
        onSelect: selected.add,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Choose research'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('turn-action-thumbnail-research')),
      findsOneWidget,
    );
    final main = find.byKey(const ValueKey('end-turn'));
    final menu = find.byKey(const ValueKey('turn-action-menu'));
    expect(tester.getSize(main), const Size(184, 48));
    expect(tester.getSize(menu), const Size(50, 48));
    expect(tester.getTopLeft(menu).dx, tester.getTopRight(main).dx);
    expect(
      tester.widget<Text>(find.text('Choose research')).style!.fontFamily,
      AonwTypography.bodyFamily,
    );
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.text('Commander'), findsOneWidget);
    expect(find.text('Preview City production'), findsOneWidget);
    expect(find.text('Choose research'), findsNWidgets(2));
    for (final kind in ['Awaiting orders', 'City', 'Research']) {
      expect(find.text(kind), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey(('turn-action-menu-item', 1))));
    await tester.pumpAndSettle();
    expect(selected, [turnActionTestTargets[1]]);
    expect(primaryCalls, 0);
    await tester.tap(main);
    await tester.pumpAndSettle();
    expect(primaryCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'engine activation guard disables main and action list together',
    (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        turnActionButtonTestApp(
          onPrimary: () => calls++,
          onSelect: (_) => calls++,
          canActivate: false,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Choose research'), findsOneWidget);
      final menu = find.byType(PopupMenuButton<PendingTurnActionView>);
      expect(
        tester.widget<PopupMenuButton<PendingTurnActionView>>(menu).enabled,
        isFalse,
      );
      await tester.tap(find.byKey(const ValueKey('end-turn')));
      await tester.tap(find.byKey(const ValueKey('turn-action-menu')));
      await tester.pumpAndSettle();
      expect(
        find.byType(CheckedPopupMenuItem<PendingTurnActionView>),
        findsNothing,
      );
      expect(calls, 0);
    },
  );

  for (final size in [const Size(320, 568), const Size(667, 375)]) {
    testWidgets('compact command keeps touch areas at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        turnActionButtonTestApp(size: size, onPrimary: () {}, onSelect: (_) {}),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const ValueKey('end-turn'))),
        const Size(184, 48),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('turn-action-menu'))),
        const Size(48, 48),
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final locale in ['en', 'pl', 'de', 'nl', 'es', 'fr']) {
    testWidgets('action list stays usable at 200% in $locale', (tester) async {
      const size = Size(390, 844);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final selected = <PendingTurnActionView>[];
      await tester.pumpWidget(
        turnActionButtonTestApp(
          size: size,
          locale: Locale(locale),
          scale: 2,
          onPrimary: () {},
          onSelect: selected.add,
        ),
      );
      await tester.pumpAndSettle();
      final menu = find.byKey(const ValueKey('turn-action-menu'));
      expect(tester.getRect(menu).right, lessThanOrEqualTo(size.width - 10));
      expect(tester.getSize(menu).width, greaterThanOrEqualTo(48));
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey(('turn-action-menu-item', 2))),
      );
      await tester.tap(
        find.byKey(const ValueKey(('turn-action-menu-item', 2))),
      );
      await tester.pumpAndSettle();
      expect(selected, [turnActionTestTargets[2]]);
      expect(tester.takeException(), isNull);
    });
  }
}
