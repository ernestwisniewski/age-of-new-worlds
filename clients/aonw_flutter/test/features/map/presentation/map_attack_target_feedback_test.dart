import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/map/application/attack_selection_intent.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_target_feedback.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/attack_test_fixture.dart';
import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  final scene = testMapScene(
    units: [
      testVisibleUnit(),
      testVisibleUnit(
        id: 'defender',
        ownerPlayerId: 'enemy',
        coordinate: (col: 1, row: 0),
      ),
    ],
  );
  final selecting = MapInteractionState(
    selected: const (col: 0, row: 0),
    selectedUnitId: 'preview-commander',
    moveTargeting: true,
    attackTargeting: AttackSelectionIntent(
      unitId: 'preview-commander',
      stamp: testSessionStamp(),
    ),
    actionDeck: ActionDeckViewState(
      unitId: 'preview-commander',
      options: attackTestOptions(),
    ),
  );
  List<MapHexCoordinate> targets(
    MapInteractionState interaction, {
    PlayerMapView? player,
  }) => projectAttackTargetCoordinates(
    map: scene.map,
    player: player ?? scene.player,
    interaction: interaction,
  );
  MapTargetFeedbackView? feedback(
    MapInteractionState interaction,
    MapHexCoordinate cursor, {
    PlayerMapView? player,
  }) => projectMapTargetFeedback(
    map: scene.map,
    player: player ?? scene.player,
    interaction: interaction,
    cursor: cursor,
  );

  test(
    'engine-listed attack overrides movement and does not infer other enemies',
    () {
      expect(targets(selecting), [(col: 1, row: 0)]);
      final target = feedback(selecting, (col: 1, row: 0))!;
      expect(target.kind, MapTargetFeedbackKind.attack);
      expect(target.status, MapTargetFeedbackStatus.available);
      expect(target.costUnits, isNull);
      expect(
        feedback(selecting, (col: 1, row: 1))!.status,
        MapTargetFeedbackStatus.informational,
      );
      expect(targets(selecting.copyWith(clearAttackTargeting: true)), isEmpty);
    },
  );

  test(
    'option identity and hidden or merely discovered targets are not markers',
    () {
      for (final visible in [
        const <MapHexCoordinate>[],
        const [(col: 0, row: 0)],
      ]) {
        final player = targetFeedbackPlayer(
          scene.player,
          fog: MapFogView(
            enabled: true,
            discoveredHexes: const [(col: 0, row: 0), (col: 1, row: 0)],
            visibleHexes: visible,
          ),
        );
        expect(targets(selecting, player: player), isEmpty);
        expect(
          feedback(selecting, (col: 1, row: 0), player: player)!.kind,
          MapTargetFeedbackKind.inspect,
        );
      }
      expect(
        targets(
          selecting.copyWith(
            actionDeck: ActionDeckViewState(
              unitId: 'preview-commander',
              options: attackTestOptions(
                targets: [attackTestTarget(id: 'different-defender')],
              ),
            ),
          ),
        ),
        isEmpty,
      );
    },
  );

  test('all stamp components and actor changes remove persistent targets', () {
    final stamp = scene.player.stamp;
    for (final changed in [
      testSessionStamp(revision: 1),
      testSessionStamp(stateDigest: 'other'),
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
      expect(
        targets(
          selecting,
          player: targetFeedbackPlayer(scene.player, stamp: changed),
        ),
        isEmpty,
      );
    }
    expect(
      targets(
        selecting,
        player: targetFeedbackPlayer(scene.player, actorPlayerId: 'other'),
      ),
      isEmpty,
    );
    expect(targets(selecting.copyWith(selectedUnitId: 'different')), isEmpty);
  });

  test(
    'loading, query failure and mismatched query unit suppress target list',
    () {
      for (final deck in [
        ActionDeckViewState(
          unitId: 'preview-commander',
          loading: true,
          options: attackTestOptions(),
        ),
        ActionDeckViewState(unitId: 'other', options: attackTestOptions()),
        ActionDeckViewState(
          unitId: 'preview-commander',
          options: attackTestOptions(unitId: 'other'),
        ),
        ActionDeckViewState(
          unitId: 'preview-commander',
          inFlightAction: UnitActionKindView.skip,
          options: attackTestOptions(),
        ),
        ActionDeckViewState(
          unitId: 'preview-commander',
          queryFailure: const UnitActionFailure(
            UnitActionFailureViewCode.requestFailed,
          ),
          options: attackTestOptions(),
        ),
      ]) {
        expect(targets(selecting.copyWith(actionDeck: deck)), isEmpty);
      }
    },
  );

  test(
    'duplicate options produce one coordinate and unlisted defender stays unknown',
    () {
      final interaction = selecting.copyWith(
        actionDeck: ActionDeckViewState(
          unitId: 'preview-commander',
          options: attackTestOptions(
            targets: [attackTestTarget(), attackTestTarget()],
          ),
        ),
      );
      expect(targets(interaction), [(col: 1, row: 0)]);
      final empty = selecting.copyWith(
        actionDeck: ActionDeckViewState(
          unitId: 'preview-commander',
          options: attackTestOptions(targets: []),
        ),
      );
      expect(
        feedback(empty, (col: 1, row: 0))!.status,
        MapTargetFeedbackStatus.informational,
      );
    },
  );

  test(
    'matching preview/loading supplies touch feedback within current options',
    () {
      final previewed = selecting.copyWith(
        combat: CombatState(
          attackerUnitId: 'preview-commander',
          defenderCoordinate: (col: 1, row: 0),
          preview: testCombatPreviewView(),
        ),
      );
      expect(
        feedback(previewed, (col: 1, row: 0))!.status,
        MapTargetFeedbackStatus.available,
      );
      expect(
        feedback(
          previewed.copyWith(combat: previewed.combat!.copyWith(loading: true)),
          (col: 1, row: 0),
        )!.status,
        MapTargetFeedbackStatus.pending,
      );
    },
  );
}
