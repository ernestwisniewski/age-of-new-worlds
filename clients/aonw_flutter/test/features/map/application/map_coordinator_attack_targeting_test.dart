import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_attack_options_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  test(
    'engine affordance opens and cancels without executing an order',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.select();
      expect(h.controller.canStartAttackTargeting, isTrue);
      expect(h.ready.recipient.turnView.canEndTurn, isTrue);
      expect(h.ready.turnAction.pendingWork.view!.actions, isEmpty);
      h.controller.startAttackTargeting();
      expect(h.ready.interaction.attackTargeting?.unitId, 'preview-commander');
      expect(h.controller.hasPrimaryManualDecision, isTrue);
      expect(h.ready.interaction.moveTargeting, isFalse);
      expect(h.controller.canToggleMoveTargeting, isFalse);
      h.controller.cancelInteraction();
      expect(h.ready.interaction.attackTargeting, isNull);
      expect(h.controller.hasPrimaryManualDecision, isFalse);
      expect(h.ready.interaction.selectedUnitId, 'preview-commander');
      expect(h.ready.interaction.selected, (col: 0, row: 0));
      expect(h.session.combatPreviewCalls, 0);
      expect(h.session.combatAttackCalls, 0);
      expect(h.session.unitActionCalls, 0);
    },
  );

  test(
    'invalid clicks preserve attacker and never take the movement path',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.select();
      h.controller.startAttackTargeting();
      for (final coordinate in [
        null,
        (col: 0, row: 0),
        (col: 2, row: 0),
        (col: 8, row: 8),
      ]) {
        h.controller.select(coordinate);
        await pumpEventQueue();
        expect(h.ready.interaction.selectedUnitId, 'preview-commander');
        expect(h.ready.interaction.attackTargeting, isNotNull);
      }
      expect(h.session.combatPreviewCalls, 0);
      expect(h.movement.routeCalls, 0);
      expect(h.movement.moveCalls, 0);
    },
  );

  test(
    'legal engine target previews exactly once and cancel retains selection',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.select();
      h.controller.startAttackTargeting();
      h.controller.select((col: 1, row: 0));
      await pumpEventQueue();
      expect(h.session.combatPreviewCalls, 1);
      expect(h.session.lastCombatDefender, (col: 1, row: 0));
      expect(h.ready.interaction.combat?.preview?.target.id, 'defender');
      expect(h.controller.canConfirmCombat, isTrue);
      h.controller.cancelInteraction();
      await pumpEventQueue();
      expect(h.ready.interaction.attackTargeting, isNull);
      expect(h.ready.interaction.combat, isNull);
      expect(h.ready.interaction.selectedUnitId, 'preview-commander');
      expect(h.controller.canStartAttackTargeting, isTrue);
      expect(h.session.combatAttackCalls, 0);
      expect(h.session.unitActionCalls, 0);
    },
  );

  test(
    'empty target list still opens the picker when engine permits it',
    () async {
      final h = _Harness(targets: const []);
      addTearDown(h.controller.dispose);
      await h.select();
      h.controller.startAttackTargeting();
      h.controller.select((col: 1, row: 0));
      await pumpEventQueue();
      expect(h.ready.interaction.attackTargeting, isNotNull);
      expect(h.session.combatPreviewCalls, 0);
    },
  );

  test('engine blocker keeps the picker closed', () async {
    final h = _Harness(enabled: false);
    addTearDown(h.controller.dispose);
    await h.select();
    expect(h.controller.canStartAttackTargeting, isFalse);
    h.controller.startAttackTargeting();
    expect(h.ready.interaction.attackTargeting, isNull);
  });

  test('stale selected-unit options never enable the picker', () async {
    final h = _Harness(optionsStamp: testSessionStamp(stateDigest: 'd' * 64));
    addTearDown(h.controller.dispose);
    await h.select();
    expect(h.controller.canStartAttackTargeting, isFalse);
    h.controller.startAttackTargeting();
    expect(h.ready.interaction.attackTargeting, isNull);
  });

  test(
    'cursor navigation and primary action preserve manual attack intent',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.select();
      h.controller.startAttackTargeting();
      h.controller.moveMapCursor((col: 2, row: 0));
      final focused = <PendingTurnActionView>[];
      await h.controller.navigateTurnActions(
        step: 1,
        endWhenEmpty: true,
        inputAvailable: () => true,
        onFocused: focused.add,
      );
      expect(h.ready.interaction.attackTargeting, isNotNull);
      expect(h.ready.interaction.selectedUnitId, 'preview-commander');
      expect(focused.single, isA<PendingUnitTurnActionView>());
      expect(h.session.endTurnCalls, 0);
    },
  );

  test('reload invalidates both attack intent and accepted preview', () async {
    final h = _Harness();
    addTearDown(h.controller.dispose);
    await h.select();
    h.controller.startAttackTargeting();
    h.controller.select((col: 1, row: 0));
    await pumpEventQueue();
    final publications = <GameSessionReady>[];
    final subscription = h.controller.changes
        .where((s) => s is GameSessionReady)
        .cast<GameSessionReady>()
        .listen(publications.add);
    addTearDown(subscription.cancel);
    await h.controller.load();
    h.controller.confirmCombat();
    expect(h.controller.canConfirmCombat, isFalse);
    expect(
      publications.every(
        (s) =>
            s.interaction.combat == null &&
            s.interaction.attackTargeting == null,
      ),
      isTrue,
    );
    expect(h.session.combatAttackCalls, 0);
  });

  test(
    'read-only inspection never loads attack affordance or enters picker',
    () async {
      final h = _Harness(readOnly: true);
      addTearDown(h.controller.dispose);
      await h.select();
      h.controller.startAttackTargeting();
      expect(h.controller.canStartAttackTargeting, isFalse);
      expect(h.ready.interaction.attackTargeting, isNull);
      expect(h.session.unitActionOptionsCalls, 0);
      expect(h.session.combatPreviewCalls, 0);
    },
  );
}

final class _Harness {
  _Harness({
    List<UnitAttackTargetView>? targets,
    bool enabled = true,
    SessionStampView? optionsStamp,
    bool readOnly = false,
  }) {
    final scene = testMapScene(
      units: [
        testVisibleUnit(
          movementUnits: 0,
          posture: VisibleUnitPosture.fortified,
        ),
        testVisibleUnit(
          id: 'defender',
          ownerPlayerId: 'enemy',
          coordinate: (col: 1, row: 0),
        ),
        testVisibleUnit(id: 'friendly', coordinate: (col: 2, row: 0)),
      ],
    );
    session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(),
      combatPreviewResult: testCombatPreviewView(),
      unitActionOptionsResult: testUnitActionOptions(
        stamp: optionsStamp,
        attack: UnitAttackOptionsView(
          supportsAttack: true,
          canStartTargeting: enabled,
          rejectionCode: enabled
              ? null
              : CombatRejectionCodeView.attackerExhausted,
          targets:
              targets ??
              [
                const UnitAttackTargetView(
                  coordinate: (col: 1, row: 0),
                  target: CombatTargetView(
                    kind: CombatTargetKindView.unit,
                    id: 'defender',
                  ),
                ),
              ],
        ),
      ),
    );
    movement = _MovementSpy(session);
    final capabilities = testGameSessionCapabilities(
      session,
      movement: movement,
    );
    controller = MapCoordinator(
      capabilities: readOnly
          ? capabilities.forViewer(map: session)
          : capabilities,
    );
  }
  late final FakeGameSession session;
  late final MapCoordinator controller;
  late final _MovementSpy movement;
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> select() async {
    await controller.load();
    controller.select((col: 0, row: 0));
    await pumpEventQueue();
  }
}

final class _MovementSpy implements MovementSessionPort {
  _MovementSpy(this.session);
  final FakeGameSession session;
  var routeCalls = 0;
  var moveCalls = 0;

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) => session.reachable(expectedRevision: expectedRevision, unitId: unitId);

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) {
    routeCalls++;
    return session.routePlan(
      expectedRevision: expectedRevision,
      unitId: unitId,
      target: target,
    );
  }

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) {
    moveCalls++;
    return session.moveUnit(
      expectedRevision: expectedRevision,
      unitId: unitId,
      target: target,
    );
  }
}
