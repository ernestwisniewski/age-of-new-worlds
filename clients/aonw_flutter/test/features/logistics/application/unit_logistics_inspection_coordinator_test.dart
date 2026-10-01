import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  for (final finished in [false, true]) {
    test(
      'readonly viewer loads logistics inspection without commands (finished: $finished)',
      () async {
        final stamp = testSessionStamp();
        final options = UnitLogisticsOptionsView(
          movementUnitsPerPoint: 2,
          merchantRouteAvailability: MerchantActionAvailabilityView.notMerchant,
          merchantTravelAvailability:
              MerchantActionAvailabilityView.notMerchant,
          stamp: stamp,
          unitId: 'worker',
          autoExplore: null,
          merchantRouteDestinations: const [],
          merchantTravelDestinations: const [],
          detachments: const [
            DetachmentOptionView(
              troopKind: LogisticsTroopKindView.warrior,
              destination: (col: 0, row: 1),
            ),
          ],
        );
        final session = FakeGameSession.success(
          testMapScene(
            outcome: finished
                ? GameOutcomeView(
                    condition: GameOutcomeConditionView.score,
                    winnerPlayerId: 'preview-player',
                    scoreByPlayerId: const {},
                  )
                : null,
            units: [
              testVisibleUnit(id: 'worker', kind: VisibleUnitKind.worker),
            ],
          ),
          logisticsOptions: options,
        );
        final coordinator = MapCoordinator(
          capabilities: testGameSessionCapabilities(
            session,
          ).forViewer(map: session),
        );
        addTearDown(coordinator.dispose);
        await coordinator.load();
        coordinator.selectUnit('worker');
        await pumpEventQueue();
        final ready = coordinator.state as GameSessionReady;
        expect(coordinator.readOnly, isTrue);
        expect(ready.interaction.selectedUnitId, 'worker');
        expect(ready.interaction.unitLogistics?.loading, isFalse);
        expect(ready.interaction.unitLogistics?.options, same(options));
        expect(session.logisticsOptionCalls, 1);
        coordinator.executeUnitLogistics(
          const DetachTroopActionView(
            unitId: 'worker',
            troopKind: LogisticsTroopKindView.warrior,
          ),
        );
        await pumpEventQueue();
        expect(session.logisticsCommandCalls, 0);
        expect(
          (coordinator.state as GameSessionReady)
              .interaction
              .unitLogistics
              ?.commandPending,
          isFalse,
        );
      },
    );
  }
}
