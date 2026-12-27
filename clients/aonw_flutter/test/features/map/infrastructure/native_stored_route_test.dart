import 'dart:io';

import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a spent unit keeps its march until one current replacement is accepted',
    () async {
      final gateway = EngineGameSessionGateway(assets: _FileAssets());
      addTearDown(gateway.close);
      final scene = await gateway.load(MapAssetPaths.starter);
      final unit = scene.player.units.single;
      final skipped = await gateway.executeUnitAction(
        expectedRevision: 0,
        unitId: unit.id,
        action: UnitActionKindView.skip,
      );
      expect(skipped.accepted, isTrue);
      const original = (col: 5, row: 4);
      final initial = await gateway.moveUnit(
        expectedRevision: 1,
        unitId: unit.id,
        target: original,
      );
      expect(initial.accepted, isTrue);
      expect(initial.player!.units.single.queuedTarget, original);
      final revision = initial.player!.stamp.revision;
      final saved = await gateway.saveSession.exportSaveDocument();
      final preview = await gateway.routePlan(
        expectedRevision: revision,
        unitId: unit.id,
        target: (col: 2, row: 2),
      );
      expect(preview.availableMovementUnits, 0);
      expect(preview.stepTurns, [1, 2]);
      expect(await gateway.saveSession.exportSaveDocument(), saved);

      final stale = await gateway.moveUnit(
        expectedRevision: revision - 1,
        unitId: unit.id,
        target: preview.target,
      );
      expect(stale.rejectionCode, CommandRejectionCodeView.staleRevision);
      expect(await gateway.saveSession.exportSaveDocument(), saved);

      final replacement = await gateway.moveUnit(
        expectedRevision: revision,
        unitId: unit.id,
        target: preview.target,
      );
      expect(replacement.accepted, isTrue);
      expect(replacement.player!.stamp.revision, revision + 1);
      final updated = replacement.player!.units.single;
      expect(updated.coordinate, unit.coordinate);
      expect(updated.queuedTarget, preview.target);
      expect(updated.queuedRoute!.stepTurns, preview.stepTurns);
    },
  );

  test(
    'retains the complete native queued route across save and resume',
    () async {
      final gateway = EngineGameSessionGateway(assets: _FileAssets());
      addTearDown(gateway.close);
      final scene = await gateway.load(MapAssetPaths.starter);
      final unit = scene.player.units.single;
      final skipped = await gateway.executeUnitAction(
        expectedRevision: 0,
        unitId: unit.id,
        action: UnitActionKindView.skip,
      );
      expect(skipped.accepted, isTrue);
      final route = await gateway.routePlan(
        expectedRevision: 1,
        unitId: unit.id,
        target: (col: 5, row: 4),
      );
      expect(route.estimatedTurns, greaterThan(1));
      expect(route.stepTurns, hasLength(route.steps.length));
      expect(route.stepTurns.first, 1);
      expect(route.stepTurns[1], 2);
      expect(route.stepTurns.last, route.estimatedTurns);
      final moved = await gateway.moveUnit(
        expectedRevision: 1,
        unitId: unit.id,
        target: route.target,
      );
      expect(moved.accepted, isTrue);
      final current = moved.player!.units.single;
      final queued = current.queuedRoute!;
      expect(queued.steps.length, greaterThan(1));
      expect(queued.stepTurns, route.stepTurns);
      expect(queued.roadStepIndices, route.roadStepIndices);
      expect(queued.steps.first.coordinate, current.coordinate);
      expect(queued.steps.last.coordinate, route.target);
      final save = await gateway.saveSession.exportSaveDocument();
      final other = EngineGameSessionGateway(assets: _FileAssets());
      addTearDown(other.close);
      final restored = await other.saveSession.openSaveDocument(
        assets: MapAssetPaths.starter,
        document: save,
      );
      final restoredRoute = restored.player.units.single.queuedRoute!;
      expect(restoredRoute.stepTurns, queued.stepTurns);
      expect(restoredRoute.roadStepIndices, queued.roadStepIndices);
      expect(
        restoredRoute.steps.map(
          (s) => (s.coordinate, s.enterCostUnits, s.cumulativeCostUnits),
        ),
        queued.steps.map(
          (s) => (s.coordinate, s.enterCostUnits, s.cumulativeCostUnits),
        ),
      );
      expect(
        restored.player.stamp.stateDigest,
        moved.player!.stamp.stateDigest,
      );
      expect(await other.saveSession.exportSaveDocument(), save);
    },
  );
}

final class _FileAssets extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}
