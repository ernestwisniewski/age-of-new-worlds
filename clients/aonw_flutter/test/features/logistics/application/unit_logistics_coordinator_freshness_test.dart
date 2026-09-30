import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'unit_logistics_workflow_fixture.dart';

void main() {
  test(
    'selection schedules one query and its explicit load is deduplicated',
    () async {
      final session = FakeGameSession.success(
        testMapScene(units: [testVisibleUnit()]),
        reachableResult: testReachableView(),
      );
      final logistics = DeferredLogisticsSession();
      final coordinator = MapCoordinator(
        capabilities: _withLogistics(session, logistics),
      );
      addTearDown(coordinator.dispose);
      await coordinator.load();
      coordinator.select((col: 0, row: 0));
      await pumpEventQueue();
      expect(logistics.queries, hasLength(1));
      logistics.queries.single.result.complete(
        logisticsOptions(unitId: 'preview-commander'),
      );
      await pumpEventQueue();
      expect(
        (coordinator.state as GameSessionReady)
            .interaction
            .unitLogistics
            ?.loading,
        isFalse,
      );
      expect(logistics.queries, hasLength(1));
    },
  );

  test(
    'recipient update clears logistics before publication and reloads once',
    () async {
      final updated = PlayerMapView.preview(
        actorPlayerId: 'preview-player',
        stamp: testSessionStamp(revision: 1, stateDigest: 'd' * 64),
        turn: 1,
        pendingAction: null,
        units: [testVisibleUnit()],
      );
      final session = FakeGameSession.success(
        testMapScene(units: [testVisibleUnit()]),
        reachableResult: testReachableView(),
        unitActionOptionsResult: testUnitActionOptions(),
        unitActionResult: UnitActionResultView.accepted(
          action: UnitActionKindView.skip,
          unitId: 'preview-commander',
          player: updated,
        ),
      );
      final logistics = DeferredLogisticsSession();
      final coordinator = MapCoordinator(
        capabilities: _withLogistics(session, logistics),
      );
      addTearDown(coordinator.dispose);
      final published = <GameSessionReady>[];
      final subscription = coordinator.changes.listen((value) {
        if (value is GameSessionReady) published.add(value);
      });
      addTearDown(subscription.cancel);
      await coordinator.load();
      coordinator.select((col: 0, row: 0));
      await pumpEventQueue();
      logistics.queries.single.result.complete(
        logisticsOptions(unitId: 'preview-commander'),
      );
      await pumpEventQueue();
      coordinator.executeUnitAction(UnitActionKindView.skip);
      await pumpEventQueue();

      expect(session.unitActionCalls, 1);
      expect(logistics.queries, hasLength(2));
      expect(logistics.queries.last.revision, 1);
      final afterUpdate = published.where(
        (value) => value.recipient.stamp.revision == 1,
      );
      expect(afterUpdate, isNotEmpty);
      for (final value in afterUpdate) {
        expect(value.interaction.unitLogistics?.options, isNull);
        expect(value.interaction.unitLogistics?.loading, isTrue);
      }
      coordinator.executeUnitLogistics(
        const AutoExploreActionView(unitId: 'preview-commander'),
      );
      expect(logistics.commands, isEmpty);
      logistics.queries.last.result.complete(
        logisticsOptions(unitId: 'preview-commander', stamp: updated.stamp),
      );
      await pumpEventQueue();
      expect(
        (coordinator.state as GameSessionReady)
            .interaction
            .unitLogistics
            ?.options
            ?.stamp
            .stateDigest,
        updated.stamp.stateDigest,
      );
      expect(logistics.queries, hasLength(2));
    },
  );
}

GameSessionCapabilities _withLogistics(
  FakeGameSession session,
  UnitLogisticsSessionPort logistics,
) {
  final base = testGameSessionCapabilities(session);
  return GameSessionCapabilities(
    map: base.map,
    hexInspection: base.hexInspection,
    empire: base.empire,
    activity: base.activity,
    cityPlanning: base.cityPlanning,
    movement: base.movement,
    combat: base.combat,
    cities: base.cities,
    logistics: logistics,
    workers: base.workers,
    production: base.production,
    artifacts: base.artifacts,
    research: base.research,
    diplomacy: base.diplomacy,
    unitActions: base.unitActions,
    turns: base.turns,
    localGame: base.localGame,
  );
}
