import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/presentation/map_hex_selection_palette_view.dart';
import 'package:aonw_flutter/features/map/read_model/hex_inspection_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/l10n/generated/aonw_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/hex_inspection_test_fixture.dart';
import '../../../support/map_object_inspection_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  test(
    'late terrain response cannot replace an exact object or reopen it',
    () async {
      final scene = testInspectionStackScene();
      final response = Completer<HexInspectionView>();
      final inspection = FakeHexInspectionSession(
        scene: scene,
        onInspect: (_, _) => response.future,
      );
      final coordinator = MapCoordinator(
        capabilities: testGameSessionCapabilities(
          FakeGameSession.success(scene, reachableResult: testReachableView()),
          hexInspection: inspection,
        ),
      );
      addTearDown(coordinator.dispose);
      await coordinator.load();
      coordinator.selectUnit('preview-commander');
      await pumpEventQueue();
      final selected = (coordinator.state as GameSessionReady).interaction;
      coordinator.inspectHex(inspectionStackHex);
      expect(
        (coordinator.state as GameSessionReady).inspection,
        isA<HexInspectionLoading>(),
      );
      coordinator.inspectArtifact(inspectionStackHex, 'stack-artifact');
      final exact = (coordinator.state as GameSessionReady).inspection;
      expect(exact, isA<ArtifactInspectionReady>());
      response.complete(
        testHexInspectionView(scene: scene, coordinate: inspectionStackHex),
      );
      await pumpEventQueue();
      expect((coordinator.state as GameSessionReady).inspection, same(exact));
      coordinator.cancelInteraction();
      expect((coordinator.state as GameSessionReady).inspection, isNull);
      expect(
        (coordinator.state as GameSessionReady).interaction,
        same(selected),
      );
    },
  );

  test(
    'object inspection validates ID and location without disturbing context',
    () async {
      final scene = testInspectionStackScene();
      final coordinator = MapCoordinator(
        capabilities: testGameSessionCapabilities(
          FakeGameSession.success(scene),
        ),
      );
      addTearDown(coordinator.dispose);
      await coordinator.load();
      coordinator.inspectObjective(inspectionStackHex, 'stack-objective');
      final before = coordinator.state;
      coordinator.inspectArtifact(inspectionStackHex, 'other-artifact');
      coordinator.inspectArtifact(inspectionStackHex, 'missing');
      coordinator.inspectObjective((col: 0, row: 0), 'stack-objective');
      coordinator.inspectObjective(inspectionStackHex, 'missing');
      coordinator.inspectFieldImprovement((col: 0, row: 0));
      expect(coordinator.state, same(before));
    },
  );

  test(
    'hidden objects cannot be opened even if an old palette supplied their IDs',
    () async {
      final scene = testInspectionStackScene(
        fog: MapFogView(
          enabled: true,
          discoveredHexes: const [],
          visibleHexes: const [],
        ),
      );
      final inspection = FakeHexInspectionSession(scene: scene);
      final coordinator = MapCoordinator(
        capabilities: testGameSessionCapabilities(
          FakeGameSession.success(scene),
          hexInspection: inspection,
        ),
      );
      addTearDown(coordinator.dispose);
      await coordinator.load();
      coordinator.inspectHex(inspectionStackHex);
      coordinator.inspectFieldImprovement(inspectionStackHex);
      coordinator.inspectArtifact(inspectionStackHex, 'stack-artifact');
      coordinator.inspectObjective(inspectionStackHex, 'stack-objective');
      await pumpEventQueue();
      expect((coordinator.state as GameSessionReady).inspection, isNull);
      expect(inspection.requests, isEmpty);
      expect(
        buildMapHexSelectionPaletteView(
          coordinate: inspectionStackHex,
          map: scene.map,
          player: scene.player,
          l10n: AonwLocalizationsEn(),
        ),
        isNull,
      );
    },
  );

  test(
    'remembered static objects remain inspectable without exposing an artifact',
    () async {
      final scene = testInspectionStackScene(
        fog: MapFogView(
          enabled: true,
          discoveredHexes: const [inspectionStackHex],
          visibleHexes: const [],
        ),
      );
      final coordinator = MapCoordinator(
        capabilities: testGameSessionCapabilities(
          FakeGameSession.success(scene),
        ),
      );
      addTearDown(coordinator.dispose);
      await coordinator.load();
      coordinator.inspectFieldImprovement(inspectionStackHex);
      expect(
        (coordinator.state as GameSessionReady).inspection,
        isA<FieldImprovementInspectionReady>(),
      );
      coordinator.inspectObjective(inspectionStackHex, 'stack-objective');
      final ready = coordinator.state as GameSessionReady;
      expect(ready.inspection, isA<ObjectiveInspectionReady>());
      coordinator.inspectArtifact(inspectionStackHex, 'stack-artifact');
      expect(coordinator.state, same(ready));
      final palette = buildMapHexSelectionPaletteView(
        coordinate: inspectionStackHex,
        map: scene.map,
        player: scene.player,
        l10n: AonwLocalizationsEn(),
      )!;
      expect(
        palette.targets.whereType<ArtifactHexSelectionTargetView>(),
        isEmpty,
      );
    },
  );

  test('recipient or revision change invalidates every object inspection', () {
    final scene = testInspectionStackScene();
    final next = PlayerMapView.preview(
      actorPlayerId: scene.player.actorPlayerId,
      stamp: testSessionStamp(revision: 1),
      turn: 1,
      pendingAction: null,
      units: const [],
    );
    final other = PlayerMapView.preview(
      actorPlayerId: 'other-player',
      stamp: scene.player.stamp,
      turn: 1,
      pendingAction: null,
      units: const [],
    );
    for (final inspection in <HexInspectionState>[
      HexStackInspectionReady(inspectionStackHex),
      UnitInspectionReady(scene.player.units.single),
      FieldImprovementInspectionReady(scene.player.fieldImprovements.single),
      ArtifactInspectionReady(inspectionStackHex, scene.player.artifacts.first),
      ObjectiveInspectionReady(scene.map.objectives.single),
    ]) {
      final state = GameSessionReady.initial(scene).withInspection(inspection);
      expect(state.withRecipient(next).inspection, isNull);
      expect(state.withRecipient(other).inspection, isNull);
      expect(state.withRecipient(scene.player).inspection, same(inspection));
    }
  });
}
