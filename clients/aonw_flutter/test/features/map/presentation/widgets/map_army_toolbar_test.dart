import 'dart:async';

import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/army/presentation/army_detail_panel.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/map_test_fixture.dart';
import 'map_army_toolbar_fixture.dart';

const _armyButton = ValueKey('open-army');
const _armyDetail = ValueKey('army-detail');
const _warriorDetach = ValueKey<(String, String, Object)>((
  'unit-logistics',
  'detachTroop',
  LogisticsTroopKindView.warrior,
));

void main() {
  for (final size in [
    const Size(390, 844),
    const Size(667, 375),
    const Size(1440, 900),
  ]) {
    testWidgets('army composition and close fit $size PL200', (tester) async {
      final fixture = ArmyToolbarFixture();
      await fixture.pump(tester, size: size, scale: 2);
      expect(find.byKey(_warriorDetach), findsNothing);
      await fixture.open(tester);
      _expectComposition(tester, warriorCount: '11');
      expect(
        tester.widget<AonwToolbarButton>(find.byKey(_armyButton)).selected,
        isTrue,
      );
      for (final kind in LogisticsTroopKindView.values) {
        final key = ValueKey<(String, String, Object)>((
          'unit-logistics',
          'detachTroop',
          kind,
        ));
        expect(find.byKey(key), findsOneWidget);
        final button = tester.widget<AonwToolbarButton>(find.byKey(key));
        expect(
          button.onPressed != null,
          kind == LogisticsTroopKindView.warrior,
        );
        expect(
          tester.getSize(find.byKey(key)).height,
          greaterThanOrEqualTo(48),
        );
      }
      final close = find.byKey(const ValueKey('close-army-detail'));
      await tester.ensureVisible(close);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byKey(_armyDetail), findsNothing);
      expect(find.byKey(_warriorDetach), findsNothing);
      expect(fixture.logistics.commands, isEmpty);
      expect(fixture.session.unitActionCalls, 0);
      expect(tester.takeException(), isNull);
    });
  }

  for (final inspection in ['exhausted', 'order', 'readOnly']) {
    testWidgets('army toggle remains available when $inspection', (
      tester,
    ) async {
      final fixture = ArmyToolbarFixture(
        exhausted: inspection == 'exhausted',
        hasOrder: inspection == 'order',
        readOnly: inspection == 'readOnly',
      );
      await fixture.pump(tester);
      expect(
        tester.widget<AonwToolbarButton>(find.byKey(_armyButton)).onPressed,
        isNotNull,
      );
      final queries = fixture.logistics.queries;
      await fixture.open(tester);
      expect(find.byKey(_armyDetail), findsOneWidget);
      expect(fixture.logistics.queries, queries);
      if (inspection == 'readOnly') {
        expect(
          tester.widget<ArmyDetailPanel>(find.byType(ArmyDetailPanel)).onDetach,
          isNull,
        );
        expect(_detachCallback(tester), isNull);
      }
      await fixture.open(tester);
      expect(find.byKey(_armyDetail), findsNothing);
      expect(fixture.logistics.queries, queries);
      expect(fixture.logistics.commands, isEmpty);
      expect(fixture.session.unitActionCalls, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'landscape PL200 opens with a complete first troop and pinned close',
    (tester) async {
      final fixture = ArmyToolbarFixture();
      await fixture.pump(tester, size: const Size(667, 375), scale: 2);
      await fixture.open(tester);
      _expectFirstArmyRowVisible(tester);
      expect(
        find.byKey(const ValueKey('end-turn')).hitTestable(),
        findsOneWidget,
      );
      final close = find.byKey(const ValueKey('close-army-detail'));
      expect(close.hitTestable(), findsOneWidget);
      expect(find.byKey(const ValueKey('inspect-selection')), findsOneWidget);
      expect(
        find.byKey(const ValueKey(('unit-action', 'fortify'))),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('map-selection-context')), findsNothing);
      await tester.drag(
        find.byKey(const ValueKey('army-detail-scroll')),
        const Offset(0, -180),
      );
      await tester.pumpAndSettle();
      final settlerDetach = find.byKey(
        const ValueKey<(String, String, Object)>((
          'unit-logistics',
          'detachTroop',
          LogisticsTroopKindView.settler,
        )),
      );
      expect(settlerDetach.hitTestable(), findsOneWidget);
      expect(close.hitTestable(), findsOneWidget);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byKey(_armyDetail), findsNothing);
      expect(fixture.logistics.commands, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  for (final bottom in [21.0, 24.0]) {
    testWidgets(
      'landscape PL200 keeps first troop visible with safe inset $bottom',
      (tester) async {
        tester.view.padding = FakeViewPadding(bottom: bottom);
        addTearDown(tester.view.resetPadding);
        final fixture = ArmyToolbarFixture();
        await fixture.pump(tester, size: const Size(667, 375), scale: 2);
        await fixture.open(tester);
        _expectFirstArmyRowVisible(tester);
        final close = find.byKey(const ValueKey('close-army-detail'));
        final endTurn = find.byKey(const ValueKey('end-turn'));
        expect(close.hitTestable(), findsOneWidget);
        expect(endTurn.hitTestable(), findsOneWidget);
        expect(tester.getRect(endTurn).bottom, lessThanOrEqualTo(375 - bottom));
        expect(fixture.logistics.commands, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('ordinary non-Commander without composition omits Army', (
    tester,
  ) async {
    final fixture = ArmyToolbarFixture(
      kind: VisibleUnitKind.warrior,
      troops: [],
    );
    await fixture.pump(tester);
    expect(find.byKey(_armyButton), findsNothing);
    expect(find.byKey(const ValueKey('inspect-selection')), findsOneWidget);
  });

  testWidgets(
    'imported non-Commander army keeps inspection and native detach',
    (tester) async {
      final fixture = ArmyToolbarFixture(kind: VisibleUnitKind.warrior);
      fixture.logistics.commandReply =
          Completer<UnitLogisticsCommandResultView>();
      await fixture.pump(tester);
      await fixture.open(tester);
      _expectComposition(tester, warriorCount: '11');
      _detachCallback(tester)!();
      await tester.pumpAndSettle();
      final returned = _returnedArmyPlayer(fixture);
      fixture.logistics.player = returned;
      fixture.logistics.commandReply!.complete(
        UnitLogisticsCommandResultView.accepted(
          player: returned,
          execution: const TroopDetachmentExecutionView(
            detachedUnitId: 'engine-detached',
            destination: (col: 1, row: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(fixture.logistics.commands, hasLength(1));
      expect(
        fixture.ready.recipient.controlledUnitById(fixture.unit.id)!.kind,
        VisibleUnitKind.warrior,
      );
      expect(find.byKey(_armyDetail), findsOneWidget);
      _expectComposition(tester, warriorCount: '4');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'one pending detach preserves counts then shows typed rejection',
    (tester) async {
      final fixture = ArmyToolbarFixture();
      fixture.logistics.commandReply =
          Completer<UnitLogisticsCommandResultView>();
      await fixture.pump(tester);
      await fixture.open(tester);
      final detach = _detachCallback(tester)!;
      detach();
      detach();
      await tester.pumpAndSettle();
      expect(fixture.logistics.commands, hasLength(1));
      final command = fixture.logistics.commands.single;
      expect(command.revision, 0);
      final action = command.action as DetachTroopActionView;
      expect(action.unitId, fixture.unit.id);
      expect(action.troopKind, LogisticsTroopKindView.warrior);
      _expectComposition(tester, warriorCount: '11');
      expect(_detachCallback(tester), isNull);
      expect(
        find.byKey(const ValueKey('army-logistics-pending')),
        findsOneWidget,
      );
      fixture.logistics.commandReply!.complete(
        const UnitLogisticsCommandResultView.rejected(
          rejectionCode:
              UnitLogisticsRejectionCodeView.detachmentDestinationUnavailable,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        fixture.ready.interaction.unitLogistics?.failure?.rejectionCode,
        UnitLogisticsRejectionCodeView.detachmentDestinationUnavailable,
      );
      expect(
        find.byKey(const ValueKey('army-logistics-error')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('army-logistics-pending')),
        findsNothing,
      );
      expect(_detachCallback(tester), isNull);
      _expectComposition(tester, warriorCount: '11');
      detach();
      expect(fixture.logistics.commands, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('accepted detach uses returned projection and preserves detail', (
    tester,
  ) async {
    final fixture = ArmyToolbarFixture();
    fixture.logistics.commandReply =
        Completer<UnitLogisticsCommandResultView>();
    await fixture.pump(tester);
    await fixture.open(tester);
    final oldDetach = _detachCallback(tester)!;
    oldDetach();
    await tester.pumpAndSettle();
    _expectComposition(tester, warriorCount: '11');
    final returned = _returnedArmyPlayer(fixture);
    fixture.logistics.player = returned;
    fixture.logistics.commandReply!.complete(
      UnitLogisticsCommandResultView.accepted(
        player: returned,
        execution: const TroopDetachmentExecutionView(
          detachedUnitId: 'engine-detached',
          destination: (col: 1, row: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(fixture.ready.recipient.stamp.revision, 1);
    expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
    expect(find.byKey(_armyDetail), findsOneWidget);
    _expectComposition(tester, warriorCount: '4');
    expect(find.text('10'), findsNothing);
    expect(fixture.logistics.queries, 2);
    expect(_detachCallback(tester), isNotNull);
    oldDetach();
    expect(fixture.logistics.commands, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  for (final replacement in ['dismiss', 'reselect', 'reload']) {
    testWidgets('old army callback is invalid after $replacement', (
      tester,
    ) async {
      final fixture = ArmyToolbarFixture();
      await fixture.pump(tester);
      await fixture.open(tester);
      final oldDetach = _detachCallback(tester)!;
      await _replaceArmyDetail(tester, fixture, replacement);
      expect(find.byKey(_armyDetail), findsNothing);
      oldDetach();
      expect(fixture.logistics.commands, isEmpty);
      await fixture.open(tester);
      expect(_detachCallback(tester), isNotNull);
      oldDetach();
      expect(fixture.logistics.commands, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Tab Enter Escape and gamepad Back inspect without commands', (
    tester,
  ) async {
    final fixture = ArmyToolbarFixture();
    final navigation = MapGamepadNavigation(
      onOwnerChanged: () {},
      returnToMap: () {},
    )..setAvailable(true);
    addTearDown(navigation.dispose);
    await fixture.pump(tester, navigation: navigation);
    final armyFocus = tester
        .widget<AonwToolbarButton>(find.byKey(_armyButton))
        .focusNode!;
    armyFocus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byKey(_armyDetail), findsOneWidget);
    expect(navigation.hasOpenPanel, isTrue);
    await _tabToClose(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(_armyDetail), findsNothing);
    expect(armyFocus.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(navigation.handleCommand(MapInputCommand.cancel), isTrue);
    await tester.pumpAndSettle();
    expect(find.byKey(_armyDetail), findsNothing);
    expect(armyFocus.hasFocus, isTrue);
    expect(fixture.logistics.commands, isEmpty);
    expect(fixture.session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });
}

VoidCallback? _detachCallback(WidgetTester tester) =>
    tester.widget<AonwToolbarButton>(find.byKey(_warriorDetach)).onPressed;

void _expectFirstArmyRowVisible(WidgetTester tester) {
  final viewport = tester.getRect(
    find.byKey(const ValueKey('army-detail-scroll')),
  );
  for (final finder in [
    find.byKey(const ValueKey(('army-troop', 'warrior'))),
    find.byKey(const ValueKey(('army-troop-count', 'warrior'))),
    find.byKey(_warriorDetach),
  ]) {
    final bounds = tester.getRect(finder);
    expect(viewport.contains(bounds.topLeft), isTrue);
    expect(
      viewport.contains(bounds.bottomRight - const Offset(0.1, 0.1)),
      isTrue,
    );
  }
  expect(find.byKey(_warriorDetach).hitTestable(), findsOneWidget);
}

void _expectComposition(WidgetTester tester, {required String warriorCount}) {
  expect(find.byKey(const ValueKey(('army-troop', 'warrior'))), findsOneWidget);
  expect(find.text('Wojownik'), findsOneWidget);
  expect(find.text('Łucznik'), findsOneWidget);
  expect(find.text('Osadnik'), findsOneWidget);
  final count = find.byKey(const ValueKey(('army-troop-count', 'warrior')));
  expect(tester.widget<Text>(count).data, warriorCount);
}

PlayerMapView _returnedArmyPlayer(ArmyToolbarFixture fixture) =>
    PlayerMapView.preview(
      actorPlayerId: fixture.scene.player.actorPlayerId,
      stamp: testSessionStamp(revision: 1, stateDigest: 'd' * 64),
      turn: fixture.scene.player.turn,
      pendingAction: null,
      units: [
        testVisibleUnit(
          id: fixture.unit.id,
          name: fixture.unit.name,
          kind: fixture.unit.kind,
          army: const [
            VisibleArmyTroopView(kind: 'warrior', count: 4),
            VisibleArmyTroopView(kind: 'archer', count: 3),
            VisibleArmyTroopView(kind: 'settler', count: 2),
          ],
        ),
        testVisibleUnit(id: 'engine-detached', coordinate: (col: 1, row: 0)),
      ],
    );

Future<void> _replaceArmyDetail(
  WidgetTester tester,
  ArmyToolbarFixture fixture,
  String replacement,
) async {
  if (replacement == 'dismiss') {
    await tester.tap(find.byKey(const ValueKey('close-army-detail')));
  } else if (replacement == 'reselect') {
    fixture.controller.selectUnit('other-unit');
    await tester.pumpAndSettle();
    fixture.controller.selectUnit(fixture.unit.id);
  } else {
    final oldInstance = fixture.controller.clientSessionIdentity!.instance;
    await fixture.controller.load();
    expect(
      fixture.controller.clientSessionIdentity!.instance,
      isNot(same(oldInstance)),
    );
    fixture.controller.selectUnit(fixture.unit.id);
  }
  await tester.pumpAndSettle();
}

Future<void> _tabToClose(WidgetTester tester) async {
  final closeIcon = find.descendant(
    of: find.byKey(const ValueKey('close-army-detail')),
    matching: find.byIcon(Icons.close),
  );
  final closeFocus = Focus.of(tester.element(closeIcon));
  for (var attempt = 0; attempt < 12 && !closeFocus.hasFocus; attempt++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
  }
  expect(closeFocus.hasFocus, isTrue);
}
