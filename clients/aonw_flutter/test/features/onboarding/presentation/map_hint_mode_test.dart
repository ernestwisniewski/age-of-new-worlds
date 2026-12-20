import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/onboarding/presentation/map_hint_menu.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/active_unit_order_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
  final state = GameSessionReady.initial(testMapScene(units: [unit]));
  MapHintMode? mode(MapInteractionState interaction) =>
      MapHintMode.forSession(state.withInteraction(interaction));

  test(
    'the combat forecast replaces movement help until the attack resolves',
    () {
      final preview = testCombatPreviewView();
      final combat = CombatState(
        attackerUnitId: preview.attackerUnitId,
        defenderCoordinate: preview.defenderCoordinate,
        preview: preview,
      );
      final targeting = MapInteractionState(
        moveTargeting: true,
        combat: combat,
      );
      expect(mode(targeting), MapHintMode.forecast);
      expect(
        mode(
          targeting.copyWith(
            combat: combat.copyWith(lastExecution: testCombatExecutionView()),
          ),
        ),
        MapHintMode.movement,
      );
    },
  );

  test('city help follows the active tile selection', () {
    expect(
      mode(const MapInteractionState(city: CityState(cityId: 'c'))),
      isNull,
    );
    for (final (management, expected) in [
      (CityManagementMode.workedHexes, MapHintMode.workedHexes),
      (CityManagementMode.expansion, MapHintMode.expansion),
    ]) {
      final city = CityState(cityId: 'c', managementMode: management);
      expect(mode(MapInteractionState(city: city)), expected);
    }
  });

  test('merchant help distinguishes a round trip from a one-way journey', () {
    for (final (selection, expected) in [
      (MerchantSelectionMode.tradeRoute, MapHintMode.tradeRoute),
      (MerchantSelectionMode.travelToCity, MapHintMode.travelToCity),
    ]) {
      final logistics = UnitLogisticsState(
        unitId: 'merchant',
        merchantSelection: MerchantSelectionIntent(
          mode: selection,
          unitId: 'merchant',
          stamp: state.recipient.stamp,
          actorPlayerId: state.recipient.actorPlayerId,
          scope: null,
          queryCorrelationId: 1,
        ),
      );
      expect(mode(MapInteractionState(unitLogistics: logistics)), expected);
    }
  });

  test(
    'worker help requires current options and an available toolbar action',
    () {
      WorkerState worker({int revision = 0}) => WorkerState(
        unitId: unit.id,
        options: WorkerOptionsView(
          stamp: testSessionStamp(revision: revision),
          unitId: unit.id,
          coordinate: unit.coordinate,
          improvements: const [
            WorkerImprovementOptionView(
              improvement: FieldImprovementKind.farm,
              buildTurns: 3,
            ),
          ],
          canAssign: false,
          canBuildRoad: false,
          automation: null,
        ),
      );
      final selection = MapInteractionState(
        selectedUnitId: unit.id,
        worker: worker(),
      );
      expect(mode(selection), MapHintMode.workerImprovement);
      expect(
        mode(selection.copyWith(moveTargeting: true)),
        MapHintMode.movement,
      );
      final order = testUnitActionOptions(
        activeOrder: const ActiveUnitOrderView(
          kind: ActiveUnitOrderKindView.autoWork,
          cancelCommand: ActiveUnitOrderCancelCommandView.unitCancel,
          cancellationRejectionCode: null,
        ),
      );
      for (final blocked in [
        selection.copyWith(clearSelectedUnit: true),
        selection.copyWith(worker: worker(revision: 1)),
        selection.copyWith(worker: worker().copyWith(actionsOpen: true)),
        selection.copyWith(
          actionDeck: ActionDeckViewState(unitId: unit.id, loading: true),
        ),
        selection.copyWith(
          actionDeck: ActionDeckViewState(unitId: unit.id, options: order),
        ),
      ]) {
        expect(mode(blocked), isNull);
      }
    },
  );
}
