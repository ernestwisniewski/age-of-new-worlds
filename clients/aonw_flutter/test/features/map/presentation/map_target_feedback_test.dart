import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_target_feedback.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  final scene = testMapScene(
    units: [
      testVisibleUnit(),
      testVisibleUnit(
        id: 'defender',
        ownerPlayerId: 'enemy',
        coordinate: (col: 2, row: 0),
      ),
    ],
  );
  final moving = MapInteractionState(
    selected: const (col: 1, row: 0),
    selectedUnitId: 'preview-commander',
    moveTargeting: true,
    reachable: testReachableView(),
  );
  MapTargetFeedbackView? project(
    MapInteractionState interaction, {
    MapHexCoordinate? cursor,
    PlayerMapView? player,
  }) => projectMapTargetFeedback(
    map: scene.map,
    player: player ?? scene.player,
    interaction: interaction,
    cursor: cursor,
  );

  test(
    'uses current reachable cost without treating unlisted hexes as blocked',
    () {
      final available = project(moving, cursor: (col: 1, row: 0))!;
      expect(available.kind, MapTargetFeedbackKind.move);
      expect(available.status, MapTargetFeedbackStatus.available);
      expect(available.costUnits, 4);
      final unknown = project(moving, cursor: (col: 1, row: 1))!;
      expect(unknown.status, MapTargetFeedbackStatus.informational);
      expect(unknown.costUnits, isNull);
      expect(
        project(moving, cursor: (col: 0, row: 0))!.kind,
        MapTargetFeedbackKind.inspect,
      );
    },
  );

  test(
    'suppresses availability from another revision, digest, actor or unit',
    () {
      final stamp = scene.player.stamp;
      for (final stale in [
        testSessionStamp(revision: 1),
        testSessionStamp(stateDigest: 'changed'),
        SessionStampView(
          revision: stamp.revision,
          stateDigest: stamp.stateDigest,
          mapHash: 'other-map',
          rulesetHash: stamp.rulesetHash,
        ),
        SessionStampView(
          revision: stamp.revision,
          stateDigest: stamp.stateDigest,
          mapHash: stamp.mapHash,
          rulesetHash: 'other-rules',
        ),
      ]) {
        final feedback = project(
          moving,
          player: targetFeedbackPlayer(scene.player, stamp: stale),
        )!;
        expect(feedback.status, MapTargetFeedbackStatus.informational);
        expect(feedback.costUnits, isNull);
      }
      final otherActor = project(
        moving,
        player: targetFeedbackPlayer(scene.player, actorPlayerId: 'other'),
      )!;
      expect(otherActor.kind, MapTargetFeedbackKind.inspect);
      final otherUnit = project(
        moving.copyWith(reachable: testReachableView(unitId: 'other')),
      )!;
      expect(otherUnit.status, MapTargetFeedbackStatus.informational);
    },
  );

  test(
    'keeps an exact route for touch and only uses typed target rejection',
    () {
      final route = moving.copyWith(route: testRoutePlanView());
      expect(project(route)!.coordinate, (col: 1, row: 0));
      expect(project(route)!.turns, 1);
      expect(project(route)!.status, MapTargetFeedbackStatus.available);
      final rejected = route.copyWith(
        movementError: const MapMovementFailure.rejected(
          CommandRejectionCodeView.movePathNotFound,
        ),
      );
      expect(project(rejected)!.status, MapTargetFeedbackStatus.blocked);
      expect(project(rejected)!.costUnits, isNull);
      expect(project(rejected)!.turns, isNull);
      final noRoute = project(rejected.copyWith(clearRoute: true))!;
      expect(noRoute.status, MapTargetFeedbackStatus.blocked);
      expect(noRoute.costUnits, isNull);
      expect(
        project(rejected, cursor: (col: 1, row: 1))!.status,
        MapTargetFeedbackStatus.informational,
      );
      final networkFailure = route.copyWith(
        movementError: const MapMovementFailure(
          MapMovementFailureViewCode.requestFailed,
        ),
      );
      expect(
        project(networkFailure)!.status,
        MapTargetFeedbackStatus.informational,
      );
      expect(project(networkFailure)!.turns, isNull);
      expect(project(networkFailure)!.costUnits, isNull);
      final staleFailure = route.copyWith(
        movementError: const MapMovementFailure.rejected(
          CommandRejectionCodeView.staleRevision,
        ),
      );
      expect(
        project(staleFailure)!.status,
        MapTargetFeedbackStatus.informational,
      );
    },
  );

  test('a stale route suppresses the old cost and any reachable fallback', () {
    final stale = moving.copyWith(
      route: testRoutePlanView(stamp: testSessionStamp(revision: 1)),
    );
    final feedback = project(stale)!;
    expect(feedback.status, MapTargetFeedbackStatus.informational);
    expect(feedback.costUnits, isNull);
    expect(feedback.turns, isNull);
    final otherTarget = project(stale.copyWith(selected: (col: 2, row: 1)))!;
    expect(otherTarget.coordinate, (col: 2, row: 1));
  });

  test('attack availability requires a matching disclosed combat preview', () {
    expect(
      project(moving, cursor: (col: 2, row: 0))!.kind,
      MapTargetFeedbackKind.attack,
    );
    expect(
      project(moving, cursor: (col: 2, row: 0))!.status,
      MapTargetFeedbackStatus.informational,
    );
    final combat = CombatState(
      attackerUnitId: 'preview-commander',
      defenderCoordinate: const (col: 2, row: 0),
      preview: testCombatPreviewView(defender: (col: 2, row: 0)),
    );
    expect(
      project(moving.copyWith(combat: combat))!.status,
      MapTargetFeedbackStatus.available,
    );
    expect(
      project(moving.copyWith(combat: combat.copyWith(loading: true)))!.status,
      MapTargetFeedbackStatus.pending,
    );
    final mismatch = combat.copyWith(
      preview: testCombatPreviewView(
        attackerUnitId: 'other',
        defender: (col: 2, row: 0),
      ),
    );
    expect(
      project(moving.copyWith(combat: mismatch))!.status,
      MapTargetFeedbackStatus.informational,
    );
  });

  test('hidden and off-map coordinates reveal no marker or query data', () {
    final player = targetFeedbackPlayer(
      scene.player,
      fog: MapFogView(
        enabled: true,
        discoveredHexes: const [(col: 1, row: 0)],
        visibleHexes: const [(col: 0, row: 0)],
      ),
    );
    expect(project(moving, player: player, cursor: (col: 2, row: 0)), isNull);
    expect(project(moving, cursor: (col: 99, row: 0)), isNull);
    expect(
      project(
        const MapInteractionState(),
        player: player,
        cursor: (col: 1, row: 0),
      )!.kind,
      MapTargetFeedbackKind.inspect,
    );
    final discoveredEnemy = targetFeedbackPlayer(
      scene.player,
      fog: MapFogView(
        enabled: true,
        discoveredHexes: const [(col: 2, row: 0)],
        visibleHexes: const [],
      ),
    );
    expect(
      project(moving, player: discoveredEnemy, cursor: (col: 2, row: 0))!.kind,
      MapTargetFeedbackKind.inspect,
    );
    final discoveredRoute = project(
      moving.copyWith(route: testRoutePlanView()),
      player: player,
    )!;
    expect(discoveredRoute.kind, MapTargetFeedbackKind.inspect);
    expect(discoveredRoute.status, MapTargetFeedbackStatus.informational);
    expect(discoveredRoute.costUnits, isNull);
  });

  test(
    'long press inspection overrides movement without changing its state',
    () {
      final feedback = projectMapTargetFeedback(
        map: scene.map,
        player: scene.player,
        interaction: moving,
        cursor: (col: 2, row: 0),
        inspectionCoordinate: (col: 1, row: 0),
      )!;
      expect(feedback.kind, MapTargetFeedbackKind.inspect);
      expect(feedback.coordinate, (col: 1, row: 0));
      expect(moving.selectedUnitId, 'preview-commander');
      expect(moving.moveTargeting, isTrue);
    },
  );
}
