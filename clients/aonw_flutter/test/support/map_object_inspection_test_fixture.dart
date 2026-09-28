import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';

import 'map_test_fixture.dart';

const inspectionStackHex = (col: 3, row: 3);

MapScene testInspectionStackScene({MapFogView? fog}) {
  final scene = testMapScene(
    cols: 7,
    rows: 7,
    units: [testVisibleUnit(coordinate: inspectionStackHex)],
    cities: [testCityView(center: inspectionStackHex, owned: false)],
    objectives: const [
      MapObjectiveView(
        id: 'stack-objective',
        type: MapObjectiveType.ruins,
        coordinate: inspectionStackHex,
        requiredHoldTurns: 2,
        victoryPoints: 3,
        goldPerTurn: 1,
      ),
    ],
    fieldImprovements: const [
      FieldImprovementView(
        coordinate: inspectionStackHex,
        improvement: FieldImprovementKind.mine,
      ),
    ],
    artifacts: const [
      WorldArtifactView(
        id: 'stack-artifact',
        kind: WorldArtifactKindView.prophetMask,
        location: MapArtifactLocationView(inspectionStackHex),
      ),
      WorldArtifactView(
        id: 'other-artifact',
        kind: WorldArtifactKindView.heroSword,
        location: MapArtifactLocationView((col: 0, row: 0)),
      ),
    ],
  );
  if (fog == null) return scene;
  final player = scene.player;
  return scene.withPlayer(
    PlayerMapView(
      actorPlayerId: player.actorPlayerId,
      stamp: player.stamp,
      turnMode: player.turnMode,
      participants: player.participants,
      fog: fog,
      economy: player.economy,
      research: player.research,
      victory: player.victory,
      turnView: player.turnView,
      diplomacy: player.diplomacy,
      units: player.units,
      cities: player.cities,
      artifacts: player.artifacts,
      fieldImprovements: player.fieldImprovements,
    ),
  );
}
