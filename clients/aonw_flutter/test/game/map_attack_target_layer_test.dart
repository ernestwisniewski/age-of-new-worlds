import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/application/attack_selection_intent.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/game/map/map_selection_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/attack_test_fixture.dart';
import '../support/map_target_feedback_test_fixture.dart';
import '../support/map_test_fixture.dart';

void main() {
  test(
    'persistent legal target survives cursor changes and clears on stale scope',
    () {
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
      final cache = MapStaticRenderCache.build(scene.map);
      final interaction = MapInteractionState(
        selected: const (col: 0, row: 0),
        selectedUnitId: 'preview-commander',
        attackTargeting: AttackSelectionIntent(
          unitId: 'preview-commander',
          stamp: testSessionStamp(),
        ),
        actionDeck: ActionDeckViewState(
          unitId: 'preview-commander',
          options: attackTestOptions(),
        ),
      );
      final layer = MapSelectionLayerComponent();
      layer.applySelection(cache, interaction, scene.player, map: scene.map);
      expect(layer.debugAttackTargets, [(col: 1, row: 0)]);
      layer.applyCursor(cache, (col: 1, row: 1));
      expect(layer.debugAttackTargets, [(col: 1, row: 0)]);
      final recorder = ui.PictureRecorder();
      layer.render(ui.Canvas(recorder));
      recorder.endRecording().dispose();
      layer.applySelection(
        cache,
        interaction,
        targetFeedbackPlayer(
          scene.player,
          stamp: testSessionStamp(revision: 1),
        ),
        map: scene.map,
      );
      expect(layer.debugAttackTargets, isEmpty);
      layer.applySelection(cache, interaction, scene.player, map: scene.map);
      expect(layer.debugAttackTargets, hasLength(1));
      layer.clearLayer();
      expect(layer.debugAttackTargets, isEmpty);
      expect(layer.isVisible, isFalse);
    },
  );
}
