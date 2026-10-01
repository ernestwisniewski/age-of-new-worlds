import 'dart:async';

import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_workflow.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';

import '../../../support/map_test_fixture.dart';

final class LogisticsWorkflowFixture {
  LogisticsWorkflowFixture() {
    workflow = UnitLogisticsWorkflow(
      session: session,
      diagnosticReporter: (code, _, _) => diagnostics.add(code),
    );
    select('unit-a');
  }

  final session = DeferredLogisticsSession();
  late final UnitLogisticsWorkflow workflow;
  GameSessionReady state = GameSessionReady.initial(
    testMapScene(
      units: [
        testVisibleUnit(id: 'unit-a'),
        testVisibleUnit(id: 'unit-b'),
      ],
    ),
  );
  final published = <GameSessionReady>[];
  final diagnostics = <String>[];
  Object scope = Object();
  bool disposed = false;
  void Function(GameSessionReady)? afterPublication;
  UnitLogisticsState get logistics => state.interaction.unitLogistics!;

  void select(String unitId) => state = state.withInteraction(
    MapInteractionState(
      selected: (col: 0, row: 0),
      selectedUnitId: unitId,
      unitLogistics: UnitLogisticsState.loading(unitId),
    ),
  );

  void recipient({SessionStampView? stamp, String actor = 'preview-player'}) {
    state = state.withRecipient(
      PlayerMapView.preview(
        actorPlayerId: actor,
        stamp: stamp ?? testSessionStamp(),
        turn: 1,
        pendingAction: null,
        units: [
          testVisibleUnit(id: 'unit-a', ownerPlayerId: actor),
          testVisibleUnit(id: 'unit-b', ownerPlayerId: actor),
        ],
      ),
    );
  }

  void publish(GameSessionReady value) {
    state = value;
    published.add(value);
    afterPublication?.call(value);
  }

  void load() => workflow.load(
    unitId: state.interaction.selectedUnitId!,
    readState: () => state,
    publish: publish,
    readScope: () => scope,
    isDisposed: () => disposed,
  );

  void execute([UnitLogisticsActionView? action]) => workflow.execute(
    action: action ?? const AutoExploreActionView(unitId: 'unit-a'),
    readState: () => state,
    publish: publish,
    readScope: () => scope,
    isDisposed: () => disposed,
  );

  void readyOptions() => state = state.withInteraction(
    state.interaction.copyWith(
      unitLogistics: UnitLogisticsState(
        unitId: 'unit-a',
        options: logisticsOptions(),
      ),
    ),
  );
}

final class DeferredLogisticsSession implements UnitLogisticsSessionPort {
  final queries =
      <
        ({
          int revision,
          String unitId,
          Completer<UnitLogisticsOptionsView> result,
        })
      >[];
  final commands =
      <
        ({
          int revision,
          UnitLogisticsActionView action,
          Completer<UnitLogisticsCommandResultView> result,
        })
      >[];

  @override
  Future<UnitLogisticsOptionsView> unitLogisticsOptions({
    required int expectedRevision,
    required String unitId,
  }) {
    final result = Completer<UnitLogisticsOptionsView>();
    queries.add((revision: expectedRevision, unitId: unitId, result: result));
    return result.future;
  }

  @override
  Future<UnitLogisticsCommandResultView> executeUnitLogistics({
    required int expectedRevision,
    required UnitLogisticsActionView action,
  }) {
    final result = Completer<UnitLogisticsCommandResultView>();
    commands.add((revision: expectedRevision, action: action, result: result));
    return result.future;
  }
}

UnitLogisticsOptionsView logisticsOptions({
  String unitId = 'unit-a',
  SessionStampView? stamp,
  int cost = 4,
}) => UnitLogisticsOptionsView(
  movementUnitsPerPoint: 2,
  merchantRouteAvailability: MerchantActionAvailabilityView.notMerchant,
  merchantTravelAvailability: MerchantActionAvailabilityView.notMerchant,
  stamp: stamp ?? testSessionStamp(),
  unitId: unitId,
  autoExplore: AutoExploreOptionView(
    target: (col: 1, row: 0),
    totalCostUnits: cost,
  ),
  merchantRouteDestinations: const [],
  merchantTravelDestinations: const [],
  detachments: const [],
);

SessionStampView changedLogisticsStamp(String field) => SessionStampView(
  revision: field == 'revision' ? 1 : 0,
  stateDigest: field == 'stateDigest' ? 'd' * 64 : 'b' * 64,
  mapHash: field == 'mapHash' ? 'd' * 64 : 'a' * 64,
  rulesetHash: field == 'rulesetHash' ? 'd' * 64 : 'c' * 64,
);
