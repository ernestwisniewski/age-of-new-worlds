import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/turns/application/pending_turn_action_cursor.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

const _actions = <PendingTurnActionView>[
  PendingUnitTurnActionView(unitId: 'other', coordinate: (col: 0, row: 0)),
  PendingUnitTurnActionView(unitId: 'worker', coordinate: (col: 1, row: 0)),
  PendingCityProductionTurnActionView(
    cityId: 'city',
    coordinate: (col: 2, row: 1),
  ),
  PendingResearchTurnActionView(),
];

void main() {
  test('a spent garrison does not select production beneath it', () {
    final state = GameSessionReady.initial(testMapScene()).withInteraction(
      const MapInteractionState(
        selectedUnitId: 'spent',
        city: CityState(cityId: 'city'),
      ),
    );
    expect(pendingTurnActionIndex(_actions, state), -1);
    expect(pendingTurnActionAfter(_actions, state, 1), same(_actions.first));
    expect(pendingTurnActionAfter(_actions, state, -1), same(_actions.last));
  });

  test(
    'a pending worker decision anchors the menu ahead of an old selection',
    () {
      final initial = GameSessionReady.initial(
        testMapScene(
          pendingAction: const PendingWorkerActionSelectionView(
            unitId: 'worker',
            improvement: null,
          ),
        ),
      );
      final state = initial.withInteraction(
        initial.interaction.copyWith(selectedUnitId: 'other'),
      );
      expect(pendingTurnActionIndex(_actions, state), 1);
    },
  );

  test(
    'research focus anchors the menu while the map keeps its unit selection',
    () {
      final initial = GameSessionReady.initial(testMapScene());
      final state = initial.withInteraction(
        initial.interaction.copyWith(
          researchFocused: true,
          selectedUnitId: 'other',
          city: const CityState(cityId: 'city'),
        ),
      );
      expect(pendingTurnActionIndex(_actions, state), 3);
    },
  );

  test('pending city focus survives an unrelated selected city', () {
    final initial = GameSessionReady.initial(
      testMapScene(
        pendingAction: const PendingCityExpansionSelectionView(cityId: 'city'),
      ),
    );
    final state = initial.withInteraction(
      initial.interaction.copyWith(city: const CityState(cityId: 'old-city')),
    );
    expect(pendingTurnActionIndex(_actions, state), 2);
    expect(pendingTurnActionIndex(const [], state), -1);
  });
}
