import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_selection_toolbar_fixture.dart';

void main() {
  testWidgets(
    'collapsed soldier toolbar activates movement and engine command',
    (tester) async {
      final fixture = SelectionToolbarFixture(ToolbarSelectionSample.soldier);
      await fixture.pump(tester);
      expect(_details, findsNothing);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('map-selection-subtitle')))
            .data,
        'Move 6/6 • HP 8/10',
      );
      expect(find.text('LEGIO I · WARRIOR'), findsOneWidget);
      final wasTargeting = fixture.ready.interaction.moveTargeting;
      await _tap(tester, const ValueKey('unit-move-targeting'));
      expect(fixture.ready.interaction.moveTargeting, !wasTargeting);
      expect(fixture.session.unitActionCalls, 0);
      await _tap(tester, const ValueKey(('unit-action', 'fortify')));
      expect(fixture.session.unitActionCalls, 1);
      expect(fixture.session.lastUnitAction, UnitActionKindView.fortify);
      expect(fixture.session.lastUnitActionUnitId, fixture.unit.id);
      expect(fixture.session.lastUnitActionExpectedRevision, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('unit card localizes the default name and omits unknown HP', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      unitName: 'Warrior',
      hasKnownHealth: false,
    );
    await fixture.pump(tester, locale: const Locale('pl'), textScale: 1);
    expect(find.text('WOJOWNIK'), findsOneWidget);
    expect(find.text('Ruch 6/6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('collapsed worker toolbar opens and cancels a real decision', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(ToolbarSelectionSample.worker);
    await fixture.pump(tester);
    expect(_details, findsNothing);
    await _tap(tester, const ValueKey('worker-actions-toggle'));
    expect(fixture.ready.interaction.worker!.actionsOpen, isTrue);
    expect(_details, findsOneWidget);
    expect(_actionScroll, findsNothing);
    final improvement = const ValueKey((
      'worker-improvement',
      FieldImprovementKind.farm,
    ));
    await _tap(tester, improvement);
    expect(
      fixture.ready.interaction.worker!.previewedImprovement,
      FieldImprovementKind.farm,
    );
    expect(fixture.session.workerCommandCalls, 0);
    expect(
      find.byKey(const ValueKey('worker-improvement-confirm')).hitTestable(),
      findsOneWidget,
    );
    await _tap(tester, const ValueKey('cancel-map-decision'));
    expect(fixture.ready.interaction.worker!.actionsOpen, isFalse);
    expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
    expect(find.byKey(improvement), findsNothing);
    expect(find.byKey(const ValueKey('worker-actions-toggle')), findsOneWidget);
    expect(fixture.session.workerCommandCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('collapsed city toolbar opens production and territory editor', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(ToolbarSelectionSample.city);
    await fixture.pump(tester, size: const Size(667, 375));
    expect(_details, findsNothing);
    await _tap(tester, const ValueKey('open-production'));
    expect(fixture.ready.interaction.production!.catalogOpen, isTrue);
    expect(fixture.ready.interaction.city!.cityId, fixture.city.id);
    fixture.controller.setProductionCatalogOpen(false);
    await tester.pumpAndSettle();
    await _tap(tester, const ValueKey('start-worked-hex-management'));
    expect(
      fixture.ready.interaction.city!.managementMode,
      CityManagementMode.workedHexes,
    );
    expect(_details, findsOneWidget);
    final toolbarBounds = tester.getRect(_actionScroll);
    await tester.drag(_details, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getRect(_actionScroll), toolbarBounds);
    await _tap(tester, const ValueKey('cancel-city-management'));
    expect(fixture.ready.interaction.city!.managementMode, isNull);
    expect(fixture.session.cityCommandCalls, 0);
    expect(fixture.session.productionCommandCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('landscape city management remains cancelable after collapse', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(ToolbarSelectionSample.city);
    await fixture.pump(tester, size: const Size(667, 375), textScale: 1);
    final selected = fixture.ready.interaction.selected;
    final scene = fixture.ready.scene;
    await _tap(tester, const ValueKey('start-worked-hex-management'));
    expect(
      fixture.ready.interaction.city!.managementMode,
      CityManagementMode.workedHexes,
    );
    expect(_details, findsOneWidget);

    await _tap(tester, const ValueKey('map-compact-deck-toggle'));
    final cancel = find.byKey(const ValueKey('cancel-city-management'));
    expect(cancel.hitTestable(), findsOneWidget);
    expect(
      find.byKey(const ValueKey('end-turn')).hitTestable(),
      findsOneWidget,
    );
    expect(_details, findsNothing);
    expect(find.byKey(const ValueKey('map-selection-context')), findsNothing);
    expect(_actionScroll, findsOneWidget);
    expect(
      find.descendant(of: _actionScroll, matching: cancel),
      findsOneWidget,
    );

    await _tap(tester, const ValueKey('cancel-city-management'));
    expect(fixture.ready.interaction.city!.managementMode, isNull);
    expect(fixture.ready.interaction.city!.cityId, fixture.city.id);
    expect(fixture.ready.interaction.selected, selected);
    expect(fixture.ready.scene, same(scene));
    expect(fixture.session.cityCommandCalls, 0);
    expect(fixture.session.productionCommandCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hex toolbar inspects the selection without changing it', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(ToolbarSelectionSample.hex);
    await fixture.pump(tester);
    expect(_details, findsNothing);
    expect(find.byKey(const ValueKey('unit-move-targeting')), findsNothing);
    expect(find.byKey(const ValueKey('worker-actions-toggle')), findsNothing);
    final interaction = fixture.ready.interaction;
    await _tap(tester, const ValueKey('inspect-selection'));
    expect(fixture.ready.inspection, isA<HexInspectionReady>());
    expect(fixture.ready.interaction, same(interaction));
    expect(fixture.inspection.requests, [
      (revision: 0, coordinate: (col: 2, row: 0)),
    ]);
    expect(fixture.session.unitActionCalls, 0);
    expect(fixture.session.cityCommandCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'landscape deck collapse preserves selection, CTA and worker decisions',
    (tester) async {
      final fixture = SelectionToolbarFixture(ToolbarSelectionSample.worker);
      await fixture.pump(tester, size: const Size(667, 375), textScale: 1);
      final context = find.byKey(const ValueKey('map-selection-context'));
      final compactToggle = const ValueKey('map-compact-deck-toggle');
      final primary = find.byKey(const ValueKey('end-turn'));
      final interaction = fixture.ready.interaction;
      final queries = _queryCounts(fixture);
      final commands = _commandCounts(fixture);
      final buttons = find.descendant(
        of: _actionScroll,
        matching: find.byType(AonwToolbarButton),
      );
      expect(buttons, findsNWidgets(9));
      expect(buttons.hitTestable(), findsNWidgets(9));
      expect(context, findsOneWidget);

      await _tap(tester, compactToggle);
      expect(_actionScroll, findsNothing);
      expect(context, findsNothing);
      expect(primary.hitTestable(), findsOneWidget);
      expect(fixture.ready.interaction, same(interaction));
      expect(_queryCounts(fixture), queries);
      expect(_commandCounts(fixture), commands);

      await _tap(tester, compactToggle);
      expect(_actionScroll, findsOneWidget);
      expect(context, findsOneWidget);
      expect(fixture.ready.interaction, same(interaction));
      expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
      expect(_queryCounts(fixture), queries);
      expect(_commandCounts(fixture), commands);

      await _tap(tester, const ValueKey('worker-actions-toggle'));
      await _tap(
        tester,
        const ValueKey(('worker-improvement', FieldImprovementKind.farm)),
      );
      final confirm = find.byKey(const ValueKey('worker-improvement-confirm'));
      final cancel = find.byKey(const ValueKey('cancel-map-decision'));
      expect(confirm.hitTestable(), findsOneWidget);
      expect(cancel.hitTestable(), findsOneWidget);
      if (find.byKey(compactToggle).evaluate().isNotEmpty) {
        await _tap(tester, compactToggle);
      }
      expect(confirm.hitTestable(), findsOneWidget);
      expect(cancel.hitTestable(), findsOneWidget);
      expect(fixture.ready.interaction.worker!.actionsOpen, isTrue);
      expect(
        fixture.ready.interaction.worker!.previewedImprovement,
        FieldImprovementKind.farm,
      );
      expect(_queryCounts(fixture), queries);
      expect(_commandCounts(fixture), commands);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('hex context token opens inspection without changing selection', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(ToolbarSelectionSample.hex);
    await fixture.pump(tester, textScale: 1);
    final interaction = fixture.ready.interaction;
    final queries = _queryCounts(fixture);
    final commands = _commandCounts(fixture);
    expect(_details, findsNothing);
    await _tap(tester, const ValueKey(('map-selection-context-token', 1)));
    expect(fixture.ready.inspection, isA<HexInspectionReady>());
    expect(fixture.ready.interaction, same(interaction));
    expect(fixture.inspection.requests, [
      (revision: 0, coordinate: (col: 2, row: 0)),
    ]);
    expect(_queryCounts(fixture), queries);
    expect(_commandCounts(fixture), commands);
    expect(_details, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reloaded session resets details and action scroll', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(ToolbarSelectionSample.worker);
    await fixture.pump(tester);
    await _tap(tester, const ValueKey('toggle-selection-details'));
    expect(_details, findsOneWidget);
    await tester.drag(_actionScroll, const Offset(-400, 0));
    await tester.pumpAndSettle();
    final scroll = tester
        .widget<SingleChildScrollView>(_actionScroll)
        .controller!;
    expect(scroll.offset, greaterThan(0));
    final session = fixture.controller.clientSessionIdentity?.instance;
    await fixture.controller.load();
    fixture.controller.selectUnit(fixture.unit.id);
    await tester.pumpAndSettle();
    expect(fixture.controller.clientSessionIdentity?.instance, isNot(session));
    expect(_details, findsNothing);
    expect(
      tester.widget<SingleChildScrollView>(_actionScroll).controller!.offset,
      0,
    );
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(390, 844),
    const Size(667, 375),
    const Size(1440, 900),
  ]) {
    for (final sample in ToolbarSelectionSample.values) {
      testWidgets('${sample.name} toolbar at $size and 200% Polish text', (
        tester,
      ) async {
        final fixture = SelectionToolbarFixture(sample);
        await fixture.pump(tester, size: size, locale: const Locale('pl'));
        expect(_details, findsNothing);
        final panel = tester.getRect(
          find.byKey(const ValueKey('map-selection-panel')),
        );
        final dock = tester.getRect(
          find.byKey(const ValueKey('map-bottom-dock')),
        );
        final turn = tester.getRect(find.byKey(const ValueKey('turn-hud')));
        final short = size.height < 520 && size.width > size.height;
        final horizontal = size.width >= 900 ? 16.0 : 10.0;
        final leftInset = short ? 64.0 : horizontal;
        final rightInset = short ? 8.0 : horizontal;
        expect(panel.left, greaterThanOrEqualTo(leftInset));
        expect(panel.right, lessThanOrEqualTo(size.width - rightInset));
        expect(
          dock.center.dx,
          closeTo((leftInset + size.width - rightInset) / 2, 0.01),
        );
        expect(panel.bottom, lessThanOrEqualTo(turn.top - 8));
        expect(turn.bottom, lessThanOrEqualTo(size.height - (short ? 6 : 10)));
        expect(
          find.ancestor(of: _actionScroll, matching: _details),
          findsNothing,
        );
        _expectSingleCommandKeys();
        final inspect = find.byKey(const ValueKey('inspect-selection'));
        expect(inspect.hitTestable(), findsOneWidget);
        final buttons = tester.widgetList<AonwToolbarButton>(
          find.descendant(
            of: _actionScroll,
            matching: find.byType(AonwToolbarButton),
          ),
        );
        expect(buttons, isNotEmpty);
        for (final button in buttons) {
          final bounds = tester.getRect(find.byWidget(button));
          expect(bounds.size, const Size(48, 48));
          expect(bounds.top, greaterThanOrEqualTo(panel.top));
          expect(bounds.bottom, lessThanOrEqualTo(panel.bottom));
        }
        expect(tester.takeException(), isNull);
        await _tap(tester, const ValueKey('toggle-selection-details'));
        expect(_details, findsOneWidget);
        expect(
          tester.getRect(_details).bottom,
          lessThanOrEqualTo(tester.getRect(_actionScroll).top),
        );
        _expectSingleCommandKeys();
        expect(tester.takeException(), isNull);
      });
    }
  }
}

final _details = find.byKey(const ValueKey('map-selection-scroll'));
final _actionScroll = find.byKey(const ValueKey('map-selection-action-scroll'));

List<int> _queryCounts(SelectionToolbarFixture fixture) => [
  fixture.session.unitActionOptionsCalls,
  fixture.session.logisticsOptionCalls,
  fixture.session.workerOptionCalls,
  fixture.session.selectionRequestOrder.length,
];

List<int> _commandCounts(SelectionToolbarFixture fixture) => [
  fixture.session.unitActionCalls,
  fixture.session.workerCommandCalls,
  fixture.session.logisticsCommandCalls,
  fixture.session.cityCommandCalls,
  fixture.session.productionCommandCalls,
  fixture.session.artifactCommandCalls,
  fixture.session.combatAttackCalls,
  fixture.session.endTurnCalls,
];

Future<void> _tap(WidgetTester tester, Key key) async {
  final action = find.byKey(key);
  expect(action, findsOneWidget);
  await tester.ensureVisible(action);
  await tester.pumpAndSettle();
  expect(action.hitTestable(), findsOneWidget);
  await tester.tap(action);
  await tester.pumpAndSettle();
}

void _expectSingleCommandKeys() {
  for (final key in const [
    ValueKey('unit-move-targeting'),
    ValueKey('inspect-selection'),
    ValueKey('worker-actions-toggle'),
    ValueKey(('unit-action', 'fortify')),
    ValueKey(('unit-action', 'skip')),
    ValueKey(('unit-action', 'cancel')),
    ValueKey('open-production'),
    ValueKey('start-worked-hex-management'),
    ValueKey('start-expansion-management'),
    ValueKey('cancel-city-management'),
    ValueKey('open-city-economy'),
    ValueKey('open-city-structures'),
    ValueKey('open-city-objectives'),
    ValueKey('open-city-artifacts'),
  ]) {
    expect(find.byKey(key).evaluate().length, lessThanOrEqualTo(1));
  }
}
