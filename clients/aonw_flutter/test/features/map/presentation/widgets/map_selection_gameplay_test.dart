import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/presentation/active_unit_order_toolbar.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/map_test_fixture.dart';
import 'map_selection_toolbar_fixture.dart';

SelectionToolbarFixture _warrior() => SelectionToolbarFixture(
  ToolbarSelectionSample.soldier,
  canHeal: false,
  unitName: 'Warrior',
  attack: UnitAttackOptionsView(
    supportsAttack: true,
    rejectionCode: CombatRejectionCodeView.attackerExhausted,
    targets: const [],
  ),
);

void main() {
  testWidgets(
    'a warrior can enter attack mode without a target and leave without issuing an order',
    (tester) async {
      final fixture = SelectionToolbarFixture(ToolbarSelectionSample.soldier);
      await fixture.pump(tester, hasMenu: true, textScale: 1);
      final attack = find.byKey(const ValueKey('unit-attack-targeting'));
      final button = tester.widget<AonwToolbarButton>(attack);
      expect(button.icon, AonwToolbarIconData.crossedSwords);
      expect(button.tooltip, contains('No targets in range.'));
      await tester.tap(attack);
      await tester.pumpAndSettle();
      expect(find.text('No targets in range.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('cancel-attack-targeting')));
      await tester.pumpAndSettle();
      expect(attack.hitTestable(), findsOneWidget);
      expect(fixture.session.combatAttackCalls, 0);
      expect(fixture.session.combatPreviewCalls, 0);
    },
  );

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('a wounded unit keeps the same fortify order in $locale', (
      tester,
    ) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        selectedHealth: (6, 10),
      );
      await fixture.pump(tester, hasMenu: true, locale: locale, textScale: 1);
      final shield = find.byKey(const ValueKey(('unit-action', 'fortify')));
      final button = tester.widget<AonwToolbarButton>(shield);
      final l10n = tester.element(shield).aonwL10n;
      expect(button.icon, AonwToolbarIconData.defense);
      expect(button.label, l10n.unitActionLabel('fortify'));
      expect(
        find.descendant(of: shield, matching: find.byIcon(Icons.add_rounded)),
        findsOneWidget,
      );
      expect(button.tooltip, contains(l10n.unitRecoveryHint(1)));
      expect(find.bySemanticsLabel(button.tooltip), findsOneWidget);
      await tester.tap(shield);
      await tester.pumpAndSettle();
      expect(fixture.session.lastUnitAction, UnitActionKindView.fortify);
      expect(fixture.session.unitActionCalls, 1);
    });
  }

  test('the shield shows no recovery estimate while options load', () {
    final l10n = lookupAonwLocalizations(const Locale('en'));
    final buttons = routineUnitToolbarButtons(
      l10n,
      null,
      false,
      (_) {},
      mapHud: true,
    );
    final shield = buttons.whereType<AonwToolbarButton>().singleWhere(
      (button) => button.key == const ValueKey(('unit-action', 'fortify')),
    );
    expect(shield.tooltip, contains(l10n.unitOrderHint('waiting')));
    expect(shield.tooltip, isNot(contains('HP')));
    expect(shield.onPressed, isNull);
  });

  testWidgets('a supplied unit announces the faster recovery on its shield', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      selectedHealth: (6, 10),
      supply: toolbarCitySupply,
    );
    await fixture.pump(tester, hasMenu: true, textScale: 1);
    final shield = find.byKey(const ValueKey(('unit-action', 'fortify')));
    final button = tester.widget<AonwToolbarButton>(shield);
    expect(button.tooltip, contains('recover 2 HP per turn'));
    expect(find.bySemanticsLabel(button.tooltip), findsOneWidget);
    expect(
      find.byKey(const ValueKey('map-selection-order-status')),
      findsNothing,
    );
    expect(fixture.session.unitActionCalls, 0);
  });

  for (final visible in [false, true]) {
    testWidgets('selected health takes precedence with visible HP $visible', (
      tester,
    ) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        hasKnownHealth: visible,
        selectedHealth: (7, 11),
      );
      await fixture.pump(tester, hasMenu: true, textScale: 1);
      expect(find.text('Move 3/3 • HP 7/11'), findsOneWidget);
      expect(fixture.session.unitActionCalls, 0);
    });
  }

  testWidgets('opening deck presents movement, attack, fortify and skip', (
    tester,
  ) async {
    final fixture = _warrior();
    await fixture.pump(tester, hasMenu: true, textScale: 1);
    if (!fixture.ready.interaction.moveTargeting) {
      fixture.controller.toggleMoveTargeting();
      await tester.pumpAndSettle();
    }
    expect(fixture.ready.interaction.moveTargeting, isTrue);
    final strip = find.byKey(const ValueKey('map-selection-action-scroll'));
    final buttons = find.descendant(
      of: strip,
      matching: find.byType(AonwToolbarButton),
    );
    expect(
      tester.widgetList<AonwToolbarButton>(buttons).map((w) => w.key),
      const [
        ValueKey('unit-move-targeting'),
        ValueKey('unit-attack-targeting'),
        ValueKey(('unit-action', 'fortify')),
        ValueKey(('unit-action', 'skip')),
      ],
    );
    for (final label in ['Move', 'Attack', 'Fortify', 'Skip']) {
      expect(
        find.descendant(of: strip, matching: find.text(label)),
        findsOneWidget,
      );
    }
    final dock = tester.getRect(find.byKey(const ValueKey('map-bottom-dock')));
    final summary = tester.getRect(
      find.byKey(const ValueKey('map-selection-context')),
    );
    expect(dock.left, 12);
    expect(dock.right, 378);
    expect(dock.bottom, 832);
    for (var index = 0; index < 4; index++) {
      expect(
        tester.getRect(buttons.at(index)),
        Rect.fromLTWH(22 + index * 87.5, summary.bottom + 4, 83.5, 52),
      );
    }
    expect(tester.widget<AonwToolbarButton>(buttons.at(1)).onPressed, isNull);
    await tester.tap(buttons.first);
    await tester.pumpAndSettle();
    expect(fixture.ready.interaction.moveTargeting, isFalse);
    expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
    expect(fixture.session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('choosing a destination keeps explicit confirmation and cancel', (
    tester,
  ) async {
    final fixture = _warrior();
    await fixture.pump(tester, hasMenu: true, textScale: 1);
    if (!fixture.ready.interaction.moveTargeting) {
      fixture.controller.toggleMoveTargeting();
      await tester.pumpAndSettle();
    }
    fixture.controller.select((col: 1, row: 0));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('confirm-move')).hitTestable(),
      findsOneWidget,
    );
    final cancel = find.byKey(const ValueKey('cancel-map-decision'));
    expect(cancel.hitTestable(), findsOneWidget);
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(fixture.ready.interaction.route, isNull);
    expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
    expect(fixture.session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'large-text inspection opens from the keyboard with movement active',
    (tester) async {
      final fixture = _warrior();
      await fixture.pump(tester, hasMenu: true, locale: const Locale('pl'));
      if (!fixture.ready.interaction.moveTargeting) {
        fixture.controller.toggleMoveTargeting();
        await tester.pumpAndSettle();
      }
      final token = find.byKey(
        const ValueKey(('map-selection-context-token', 0)),
      );
      final label = find.descendant(of: token, matching: find.byType(Text));
      Focus.of(tester.element(label)).requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(fixture.ready.inspection, isA<UnitInspectionReady>());
      expect(fixture.ready.interaction.moveTargeting, isTrue);
      expect(fixture.session.unitActionCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a stacked tile has one terrain shortcut and a separate unit chooser',
    (tester) async {
      const hex = (col: 2, row: 0);
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.hex,
        additionalUnits: [
          for (final id in ['first', 'second'])
            testVisibleUnit(id: id, ownerPlayerId: 'other', coordinate: hex),
        ],
      );
      await fixture.pump(tester, hasMenu: true, textScale: 1);
      final before = fixture.ready.interaction;
      final chooser = find.byKey(const ValueKey('inspect-selection'));
      await tester.tap(chooser);
      await tester.pumpAndSettle();
      expect(fixture.ready.inspection, isA<HexStackInspectionReady>());
      expect(fixture.inspection.requests, isEmpty);
      fixture.controller.closeHexInspection();
      await tester.pumpAndSettle();

      final token = find.byKey(
        const ValueKey(('map-selection-context-token', 0)),
      );
      expect(tester.getSemantics(token).label, 'Tile details');
      expect(
        find.byKey(const ValueKey(('map-selection-context-token', 1))),
        findsNothing,
      );
      expect(find.textContaining('2, 0'), findsNothing);
      await tester.tap(token);
      await tester.pumpAndSettle();
      expect(fixture.ready.inspection, isA<HexInspectionReady>());
      expect(fixture.inspection.requests.single.coordinate, hex);
      expect(fixture.ready.interaction, same(before));
      expect(fixture.session.unitActionCalls, 0);
    },
  );

  testWidgets(
    'a tile shows its terrain and known deposit with one details action',
    (tester) async {
      const hex = (col: 2, row: 0);
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.hex,
        fog: MapFogView(
          enabled: true,
          visibleHexes: const [hex],
          discoveredHexes: const [hex],
          discoveredResources: const {hex: MapResource.fish},
        ),
      );
      await fixture.pump(tester, hasMenu: true, textScale: 1);
      expect(find.text('Lake'), findsOneWidget);
      expect(find.text('Fish'), findsOneWidget);
      expect(find.byKey(const ValueKey('inspect-selection')), findsNothing);
      expect(find.byKey(const ValueKey('map-selection-scroll')), findsNothing);
      final details = find.byKey(
        const ValueKey(('map-selection-context-token', 0)),
      );
      expect(tester.getSize(details).height, greaterThanOrEqualTo(44));
      await tester.tap(find.text('Lake'));
      await tester.pumpAndSettle();
      expect(fixture.inspection.requests.single.coordinate, hex);
      expect(fixture.session.unitActionCalls, 0);
    },
  );

  test('resource captions hide unknown deposits and avoid duplicate icons', () {
    final tile = MapTileView(
      coordinate: (col: 0, row: 0),
      displayTerrain: MapTerrain.plains,
      yieldTerrain: MapTerrain.plains,
      movementTerrains: const [MapTerrain.plains],
      terrainTags: const [],
      resources: const [MapResource.wheat, MapResource.oil],
      height: 0,
    );
    expect(
      tile.visibleResources(
        hidden: const {MapResource.oil},
        discovered: MapResource.wheat,
      ),
      [MapResource.wheat],
    );
  });

  for (final discovered in [false, true]) {
    testWidgets('route terrain shortcut follows discovery ($discovered)', (
      tester,
    ) async {
      const target = (col: 1, row: 0);
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        fog: MapFogView(
          enabled: true,
          visibleHexes: const [(col: 0, row: 0)],
          discoveredHexes: [(col: 0, row: 0), if (discovered) target],
        ),
      );
      await fixture.pump(tester, hasMenu: true, textScale: 1);
      if (!fixture.ready.interaction.moveTargeting) {
        fixture.controller.toggleMoveTargeting();
        await tester.pumpAndSettle();
      }
      fixture.controller.select(target);
      await tester.pumpAndSettle();
      final before = fixture.ready.interaction;
      expect(before.route?.target, target);
      final terrain = find.byKey(
        const ValueKey(('map-selection-context-token', 1)),
      );
      if (discovered) {
        await tester.ensureVisible(terrain);
        await tester.pumpAndSettle();
        await tester.tap(terrain);
        await tester.pumpAndSettle();
        expect(fixture.inspection.requests, [
          (revision: 0, coordinate: target),
        ]);
      } else {
        expect(terrain, findsNothing);
        final description = find.byKey(
          const ValueKey(('map-selection-context-token', 0)),
        );
        await tester.tap(description);
        await tester.pumpAndSettle();
        expect(fixture.ready.inspection, isA<UnitInspectionReady>());
        expect(fixture.inspection.requests, isEmpty);
      }
      expect(fixture.ready.interaction, same(before));
      expect(fixture.session.unitActionCalls, 0);
    });
  }

  for (final index in [0, 1]) {
    testWidgets(
      'unit context control $index opens inspection without an order',
      (tester) async {
        final fixture = _warrior();
        await fixture.pump(tester, hasMenu: true, textScale: 1);
        expect(find.byKey(const ValueKey('inspect-selection')), findsNothing);
        final interaction = fixture.ready.interaction;
        final token = find.byKey(
          ValueKey(('map-selection-context-token', index)),
        );
        await tester.ensureVisible(token);
        await tester.pumpAndSettle();
        await tester.tap(token);
        await tester.pumpAndSettle();
        expect(fixture.ready.interaction, same(interaction));
        if (index == 0) {
          final details = fixture.ready.inspection as UnitInspectionReady;
          expect(details.unit, same(fixture.unit));
          expect(fixture.inspection.requests, isEmpty);
        } else {
          expect(fixture.ready.inspection, isA<HexInspectionReady>());
          expect(fixture.inspection.requests, [
            (revision: 0, coordinate: fixture.unit.coordinate),
          ]);
        }
        expect(fixture.session.unitActionCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
