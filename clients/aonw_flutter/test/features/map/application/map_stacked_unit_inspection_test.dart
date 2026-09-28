import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  final scene = testMapScene(
    units: [
      testVisibleUnit(),
      testVisibleUnit(
        id: 'foreign-one',
        ownerPlayerId: 'foreign',
        coordinate: (col: 1, row: 0),
        hitPoints: 3,
      ),
      testVisibleUnit(
        id: 'foreign-two',
        ownerPlayerId: 'foreign',
        coordinate: (col: 1, row: 0),
        hitPoints: 7,
      ),
    ],
  );

  test(
    'exact foreign unit inspection preserves the current order context',
    () async {
      final coordinator = MapCoordinator(
        capabilities: testGameSessionCapabilities(
          FakeGameSession.success(scene, reachableResult: testReachableView()),
        ),
      );
      addTearDown(coordinator.dispose);
      await coordinator.load();
      coordinator.selectUnit('preview-commander');
      await pumpEventQueue();
      final before = (coordinator.state as GameSessionReady).interaction;
      coordinator.inspectMapCoordinate((col: 1, row: 0));
      expect(
        (coordinator.state as GameSessionReady).inspection,
        isA<HexStackInspectionReady>(),
      );
      coordinator.selectUnit(
        'foreign-two',
        expectedCoordinate: (col: 1, row: 0),
      );
      final ready = coordinator.state as GameSessionReady;
      final inspected = ready.inspection as UnitInspectionReady;
      expect(inspected.unit.id, 'foreign-two');
      expect(inspected.unit.hitPoints, 7);
      expect(ready.interaction, same(before));
      coordinator.cancelInteraction();
      expect((coordinator.state as GameSessionReady).inspection, isNull);
      expect((coordinator.state as GameSessionReady).interaction, same(before));
    },
  );

  test(
    'a unit ID cannot be redirected to its new coordinate by an old palette',
    () async {
      final session = FakeGameSession.success(
        scene,
        reachableResult: testReachableView(),
      );
      final coordinator = MapCoordinator(
        capabilities: testGameSessionCapabilities(session),
      );
      addTearDown(coordinator.dispose);
      await coordinator.load();
      coordinator.selectUnit('preview-commander');
      await pumpEventQueue();
      coordinator.inspectUnit((col: 0, row: 0), 'preview-commander');
      final before = coordinator.state as GameSessionReady;
      final queryCount = session.selectionRequestOrder.length;
      expect(before.interaction.selectedUnitId, 'preview-commander');
      expect(before.interaction.moveTargeting, isTrue);
      coordinator.selectUnit(
        'foreign-two',
        expectedCoordinate: (col: 2, row: 0),
      );
      coordinator.selectUnit(
        'preview-commander',
        expectedCoordinate: (col: 2, row: 0),
      );
      coordinator.inspectUnit((col: 2, row: 0), 'foreign-two');
      coordinator.inspectUnit((col: 1, row: 0), 'missing');
      await pumpEventQueue();
      final after = coordinator.state as GameSessionReady;
      expect(after.interaction, same(before.interaction));
      expect(after.inspection, same(before.inspection));
      expect(after.recipient, same(before.recipient));
      expect(session.selectionRequestOrder, hasLength(queryCount));
    },
  );

  for (final discovered in [true, false]) {
    test(
      'old unit IDs do not reveal a ${discovered ? 'discovered' : 'hidden'} stack',
      () async {
        final player = targetFeedbackPlayer(
          scene.player,
          fog: MapFogView(
            enabled: true,
            discoveredHexes: discovered ? const [(col: 1, row: 0)] : const [],
            visibleHexes: const [(col: 0, row: 0)],
          ),
        );
        final session = FakeGameSession.success(
          scene.withPlayer(player),
          reachableResult: testReachableView(),
        );
        final coordinator = MapCoordinator(
          capabilities: testGameSessionCapabilities(session),
        );
        addTearDown(coordinator.dispose);
        await coordinator.load();
        coordinator.selectUnit('preview-commander');
        await pumpEventQueue();
        coordinator.inspectUnit((col: 0, row: 0), 'preview-commander');
        final before = coordinator.state as GameSessionReady;
        final queryCount = session.selectionRequestOrder.length;
        expect(before.interaction.selectedUnitId, 'preview-commander');
        expect(before.interaction.moveTargeting, isTrue);
        coordinator.inspectUnitStack((col: 1, row: 0));
        coordinator.selectUnit('foreign-two');
        coordinator.inspectUnit((col: 1, row: 0), 'foreign-two');
        await pumpEventQueue();
        final after = coordinator.state as GameSessionReady;
        expect(after.interaction, same(before.interaction));
        expect(after.inspection, same(before.inspection));
        expect(
          (after.inspection as UnitInspectionReady).unit.id,
          'preview-commander',
        );
        expect(after.recipient, same(before.recipient));
        expect(session.selectionRequestOrder, hasLength(queryCount));
      },
    );
  }
}
