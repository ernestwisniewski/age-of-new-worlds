import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

const _origin = (col: 0, row: 0);
const _target = (col: 1, row: 0);

void main() {
  test('unexplored terrain can be targeted but never inspected', () async {
    final scene = testMapScene(units: [testVisibleUnit()]);
    final player = targetFeedbackPlayer(
      scene.player,
      fog: MapFogView(
        enabled: true,
        discoveredHexes: const [_origin],
        visibleHexes: const [_origin],
      ),
    );
    final map = await _selectedUnit(scene.withPlayer(player));
    map.select(_target);
    await pumpEventQueue();
    expect((map.state as GameSessionReady).interaction.route?.target, _target);

    map.cancelInteraction();
    map.select(_target);
    await pumpEventQueue();
    final selected = (map.state as GameSessionReady).interaction;
    expect(selected.selected, isNull);
    expect(selected.selectedUnitId, isNull);
    expect(selected.route, isNull);

    map.moveMapCursor(_target);
    expect(map.hovered, _target);
    expect((map.state as GameSessionReady).interaction.selected, isNull);
  });

  test('a remembered city does not turn a move into an attack', () async {
    final scene = testMapScene(
      units: [testVisibleUnit()],
      cities: [
        testCityView(center: _target, ownerPlayerId: 'rival', owned: false),
      ],
    );
    expect(scene.player.hasVisibleForeignTargetAt(_target), isTrue);
    final player = targetFeedbackPlayer(
      scene.player,
      fog: MapFogView(
        enabled: true,
        discoveredHexes: const [_origin, _target],
        visibleHexes: const [_origin],
      ),
    );
    expect(player.hasVisibleForeignTargetAt(_target), isFalse);
    final map = await _selectedUnit(scene.withPlayer(player));
    map.select(_target);
    await pumpEventQueue();
    final preview = (map.state as GameSessionReady).interaction;
    expect(preview.route?.target, _target);
    expect(preview.combat, isNull);
  });

  test('only a second tap on a ready preview requests movement', () async {
    final map = await _selectedUnit();
    map.select(_target);
    map.select(_target);
    await pumpEventQueue();
    final preview = (map.state as GameSessionReady).interaction;
    expect(preview.route?.target, _target);
    expect(preview.movementError, isNull);

    map.select(_target);
    await pumpEventQueue();
    final result = (map.state as GameSessionReady).interaction;
    expect(
      result.movementError?.rejectionCode,
      CommandRejectionCodeView.moveTargetOccupied,
    );

    // A rejection needs a new preview before another move can be issued.
    map.select(_target);
    await pumpEventQueue();
    final retry = (map.state as GameSessionReady).interaction;
    expect(retry.route?.target, _target);
    expect(retry.movementError, isNull);
  });

  test(
    'tapping the active unit leaves movement before selecting terrain',
    () async {
      final map = await _selectedUnit();
      expect((map.state as GameSessionReady).interaction.moveTargeting, isTrue);
      map.select(_origin);
      await pumpEventQueue();
      final selected = (map.state as GameSessionReady).interaction;
      expect(selected.selectedUnitId, 'preview-commander');
      expect(selected.moveTargeting, isFalse);
      expect(selected.reachable, isNotNull);

      map.select(_origin);
      await pumpEventQueue();
      final terrain = (map.state as GameSessionReady).interaction;
      expect(terrain.selectedUnitId, isNull);
      expect(terrain.selected, _origin);

      map.select(_origin);
      await pumpEventQueue();
      final active = (map.state as GameSessionReady).interaction;
      expect(active.selectedUnitId, 'preview-commander');
      expect(active.moveTargeting, isTrue);
    },
  );

  test('the origin cancels a preview before cycling to terrain', () async {
    final map = await _selectedUnit();
    map.select(_target);
    await pumpEventQueue();
    map.select(_origin);
    await pumpEventQueue();
    final cancelled = (map.state as GameSessionReady).interaction;
    expect(cancelled.route, isNull);
    expect(cancelled.selectedUnitId, 'preview-commander');
    expect(cancelled.moveTargeting, isFalse);
    expect(cancelled.selected, _origin);

    map.select(_origin);
    await pumpEventQueue();
    final terrain = (map.state as GameSessionReady).interaction;
    expect(terrain.selected, _origin);
    expect(terrain.selectedUnitId, isNull);
    expect(terrain.reachable, isNull);
    expect(terrain.actionDeck, isNull);
  });
}

Future<MapCoordinator> _selectedUnit([MapScene? scene]) async {
  final session = FakeGameSession.success(
    scene ?? testMapScene(units: [testVisibleUnit()]),
    reachableResult: testReachableView(),
    routeResult: testRoutePlanView(),
    moveResult: const MoveUnitResultView.rejected(
      code: CommandRejectionCodeView.moveTargetOccupied,
    ),
  );
  final map = MapCoordinator(
    capabilities: testGameSessionCapabilities(session),
  );
  addTearDown(map.dispose);
  await map.load();
  map.select(_origin);
  await pumpEventQueue();
  return map;
}
