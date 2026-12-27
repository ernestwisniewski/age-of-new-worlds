import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/m2_board_fixture.dart';
import 'map_selection_toolbar_fixture.dart';

final _grid = find.byKey(const ValueKey('map-selection-action-scroll'));
final _commands = find.descendant(
  of: _grid,
  matching: find.byType(AonwToolbarButton),
);
final _next = find.byKey(const ValueKey(('selection-page', 1)));
final _previous = find.byKey(const ValueKey(('selection-page', -1)));
final _move = find.byKey(const ValueKey('unit-move-targeting'));
final _end = find.byKey(const ValueKey('end-turn'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(BoardFixture.fonts);

  for (final size in const [
    Size(390, 844),
    Size(1024, 768),
    Size(1366, 768),
    Size(1440, 900),
  ]) {
    testWidgets(
      'the warrior leaves the map clear above a short dock at $size',
      (tester) async {
        final fixture = SelectionToolbarFixture(
          ToolbarSelectionSample.soldier,
          canHeal: false,
          unitName: 'Warrior',
        );
        await fixture.pump(tester, size: size, hasMenu: true, textScale: 1);
        final dock = tester.getRect(
          find.byKey(const ValueKey('map-bottom-dock')),
        );
        expect(dock.width, size.width == 390 ? 366 : 440);
        expect(dock.height, 169);
        expect(dock.center.dx, size.width / 2);
        expect(dock.bottom, size.height - 12);
        expect(_commands, findsNWidgets(4));
        expect(_next, findsNothing);
        for (final target in [
          _move,
          _end,
          find.byKey(const ValueKey('toggle-selection-details')),
          for (var i = 0; i < 2; i++)
            find.byKey(ValueKey(('map-selection-context-token', i))),
        ]) {
          expect(target.hitTestable(), findsOneWidget);
          expect(tester.getSize(target).shortestSide, greaterThanOrEqualTo(48));
        }
      },
    );
  }

  testWidgets(
    'enlarged desktop worker orders stay on two rows without paging',
    (tester) async {
      final fixture = SelectionToolbarFixture(ToolbarSelectionSample.worker);
      await fixture.pump(
        tester,
        size: const Size(1024, 768),
        hasMenu: true,
        locale: const Locale('pl'),
        textScale: 2,
      );
      expect(_commands.hitTestable(), findsNWidgets(7));
      expect(_next, findsNothing);
      expect(tester.getSize(_grid).height, 2 * 64 + 4);
      expect(
        tester.getBottomLeft(_grid).dy,
        lessThan(tester.getTopLeft(_end).dy),
      );
      expect(_end.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a worker has two balanced rows with short captions and full hints',
    (tester) async {
      final fixture = SelectionToolbarFixture(ToolbarSelectionSample.worker);
      await fixture.pump(
        tester,
        hasMenu: true,
        textScale: 1,
        locale: const Locale('pl'),
      );
      expect(_next, findsNothing);
      expect(_commands.hitTestable(), findsNWidgets(7));
      final rows = <double, int>{};
      for (final (index, label) in [
        'Ruch',
        'Ulepsz',
        'Przypisz',
        'Droga',
        'Automat',
        'Ufortyfikuj',
        'Pomiń',
      ].indexed) {
        final item = _commands.at(index);
        expect(
          find.descendant(of: item, matching: find.text(label)),
          findsOneWidget,
        );
        final rect = tester.getRect(item);
        expect(rect.height, 52);
        expect(rect.width, greaterThanOrEqualTo(48));
        expect(rect.bottom, lessThan(tester.getTopLeft(_end).dy));
        rows.update(rect.top, (count) => count + 1, ifAbsent: () => 1);
      }
      expect(rows.values, [4, 3]);
      final automation = _commands.at(4);
      final tooltip = tester.widget<AonwToolbarButton>(automation).tooltip;
      expect(tooltip, contains(' · '));
      final hint = find.bySemanticsLabel(tooltip);
      expect(hint, findsOneWidget);
      expect(tester.getSemantics(hint).flagsCollection.isButton, isTrue);
      expect(fixture.session.workerCommandCalls, 0);
    },
  );

  testWidgets(
    'an idle city leads with production and keeps management cancel pinned',
    (tester) async {
      final fixture = SelectionToolbarFixture(ToolbarSelectionSample.city);
      await fixture.pump(tester, hasMenu: true, textScale: 1);
      expect(_commands.hitTestable(), findsNWidgets(5));
      expect(tester.getSize(_grid).height, 52);
      expect(_next, findsNothing);
      final first = tester.widget<AonwToolbarButton>(_commands.first);
      expect(first.key, const ValueKey('open-production'));
      expect(first.filled, isTrue);
      expect(find.byKey(const ValueKey('inspect-selection')), findsNothing);
      await tester.tap(
        find.byKey(const ValueKey('start-worked-hex-management')),
      );
      await tester.pumpAndSettle();
      expect(_commands, findsOneWidget);
      final cancel = find.byKey(const ValueKey('cancel-city-management'));
      expect(cancel.hitTestable(), findsOneWidget);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(fixture.ready.interaction.city!.managementMode, isNull);
      expect(fixture.session.cityCommandCalls, 0);
      expect(fixture.session.productionCommandCalls, 0);
    },
  );

  testWidgets('an active order keeps a single, explicit cancel action', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      activeOrder: const ActiveUnitOrderView(
        kind: ActiveUnitOrderKindView.healing,
        cancellationRejectionCode: null,
        cancelCommand: ActiveUnitOrderCancelCommandView.unitCancel,
      ),
    );
    await fixture.pump(tester, hasMenu: true);
    expect(_commands, findsOneWidget);
    final cancel = tester.widget<AonwToolbarButton>(_commands);
    expect(cancel.danger, isTrue);
    expect(find.text(cancel.tooltip), findsOneWidget);
    expect(_commands.hitTestable(), findsOneWidget);
    expect(fixture.session.unitActionCalls, 0);
  });

  testWidgets(
    'keyboard focus and dragging reveal hidden orders and selection resets the page',
    (tester) async {
      final fixture = SelectionToolbarFixture(ToolbarSelectionSample.worker);
      await fixture.pump(tester, hasMenu: true, size: const Size(320, 568));
      expect(_commands.last.hitTestable(), findsNothing);
      final last = find.descendant(
        of: _commands.last,
        matching: find.byType(Text),
      );
      Focus.of(tester.element(last)).requestFocus();
      await tester.pumpAndSettle();
      expect(_commands.last.hitTestable(), findsOneWidget);
      expect(tester.widget<IconButton>(_next).onPressed, isNull);
      await tester.drag(_commands.last, const Offset(210, 0));
      await tester.pumpAndSettle();
      expect(_commands.last.hitTestable(), findsNothing);
      fixture.controller.select((col: 2, row: 0));
      await tester.pumpAndSettle();
      fixture.controller.selectUnit(fixture.unit.id);
      await tester.pumpAndSettle();
      expect(_move.hitTestable(), findsOneWidget);
      expect(tester.widget<IconButton>(_previous).onPressed, isNull);
      expect(fixture.session.unitActionCalls, 0);
      expect(fixture.session.workerCommandCalls, 0);
    },
  );

  testWidgets('a focus ring leaves the whole 48px command in its row', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(ToolbarSelectionSample.worker);
    await fixture.pump(
      tester,
      hasMenu: true,
      size: const Size(667, 375),
      textScale: 1,
    );
    final caption = find.descendant(of: _move, matching: find.byType(Text));
    final node = Focus.of(tester.element(caption));
    final before = node.rect;
    expect(before.height, 48);
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(node.hasFocus, isTrue);
    expect(node.rect, before);
    expect(fixture.session.unitActionCalls, 0);
  });

  testWidgets('paging after a partial drag reveals whole commands', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(ToolbarSelectionSample.worker);
    await fixture.pump(tester, hasMenu: true);
    final start = tester.getTopLeft(_move).dx;
    final stride = tester.getTopLeft(_commands.at(1)).dx - start;
    final scroll = tester
        .widget<SingleChildScrollView>(
          find.descendant(
            of: _grid,
            matching: find.byType(SingleChildScrollView),
          ),
        )
        .controller!;
    scroll.jumpTo(stride * .5);
    await tester.pumpAndSettle();
    await tester.tap(_next);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(_commands.at(2)).dx, closeTo(start, .01));
    scroll.jumpTo(stride * 2.5);
    await tester.pumpAndSettle();
    await tester.tap(_previous);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(_commands.at(1)).dx, closeTo(start, .01));
  });

  for (final locale in AonwLocalizations.supportedLocales) {
    for (final size in const [Size(320, 568), Size(568, 320)]) {
      testWidgets(
        'all worker commands are reachable at 200% in $locale at $size',
        (tester) async {
          final fixture = SelectionToolbarFixture(
            ToolbarSelectionSample.worker,
          );
          await fixture.pump(tester, hasMenu: true, locale: locale, size: size);
          expect(_move.hitTestable(), findsOneWidget);
          expect(tester.widget<IconButton>(_previous).onPressed, isNull);
          final seen = <Key>{};
          for (var step = 0; step < 7; step++) {
            expect(tester.takeException(), isNull);
            expect(_end.hitTestable(), findsOneWidget);
            for (final command in tester.widgetList<AonwToolbarButton>(
              _commands.hitTestable(),
            )) {
              final key = command.key!;
              seen.add(key);
              final rect = tester.getRect(find.byKey(key));
              expect(rect.shortestSide, greaterThanOrEqualTo(48));
              expect(rect.overlaps(tester.getRect(_end)), isFalse);
            }
            if (tester.widget<IconButton>(_next).onPressed == null) break;
            await tester.tap(_next);
            await tester.pumpAndSettle();
          }
          expect(seen, hasLength(7));
          expect(tester.widget<IconButton>(_next).onPressed, isNull);
          await tester.tap(_previous);
          await tester.pumpAndSettle();
          expect(tester.widget<IconButton>(_next).onPressed, isNotNull);
          expect(fixture.session.workerCommandCalls, 0);
          expect(fixture.session.unitActionCalls, 0);
        },
      );
    }
  }
}
