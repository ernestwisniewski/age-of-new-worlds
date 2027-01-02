import 'dart:async';

import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_command_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_intent.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_session_port.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

const intentUnitA = 'preview-commander';
const intentUnitB = 'unit-b';

final class UnitActionIntentFixture {
  UnitActionIntentFixture({
    bool readOnly = false,
    VisibleUnitKind sourceKind = VisibleUnitKind.commander,
    WorkerOptionsView? workerOptions,
    UnitLogisticsOptionsView? logisticsOptions,
    WorkerSessionPort? workerSession,
  }) {
    map = UnitActionIntentMap(
      testMapScene(
        units: [
          testVisibleUnit(
            posture: sourceKind == VisibleUnitKind.commander
                ? VisibleUnitPosture.fortified
                : VisibleUnitPosture.active,
            kind: sourceKind,
            canOfferCityFounding: sourceKind == VisibleUnitKind.settler,
            workerBuildCharges: sourceKind == VisibleUnitKind.worker ? 2 : 0,
          ),
          testVisibleUnit(id: intentUnitB, coordinate: (col: 1, row: 0)),
        ],
      ),
    );
    session = FakeGameSession.success(
      map.scene,
      workerOptionsResult: workerOptions,
      logisticsOptions: logisticsOptions,
      turnResult: const TurnCommandResultView.rejected(
        code: TurnRejectionCodeView.staleRevision,
      ),
    );
    actions.stamp = map.scene.player.stamp;
    final capabilities = testGameSessionCapabilities(
      session,
      map: map,
      movement: UnitActionIntentMovement(() => actions.stamp),
      unitActions: actions,
      workers: workerSession,
    );
    controller = MapCoordinator(
      capabilities: readOnly ? capabilities.forViewer(map: map) : capabilities,
    );
  }

  late final UnitActionIntentMap map;
  late final FakeGameSession session;
  late final MapCoordinator controller;
  final actions = UnitActionIntentSession();

  GameSessionReady get ready => controller.state as GameSessionReady;
  UnitActionOptionsView get options => ready.interaction.actionDeck!.options!;

  Future<void> load() async {
    await controller.load();
    await select();
  }

  Future<void> select([String unitId = intentUnitA]) async {
    controller.selectUnit(unitId);
    await pumpEventQueue();
  }

  UnitActionIntent capture(UnitActionKindView action) =>
      controller.captureUnitAction(action, expectedOptions: options)!;

  void setScene(MapScene scene) {
    map.scene = scene;
    actions.stamp = scene.player.stamp;
  }

  PlayerMapView acceptedPlayer({required SessionStampView stamp}) =>
      PlayerMapView.preview(
        actorPlayerId: ready.recipient.actorPlayerId,
        stamp: stamp,
        turn: 1,
        pendingAction: null,
        units: [
          testVisibleUnit(
            ownerPlayerId: ready.recipient.actorPlayerId,
            posture: VisibleUnitPosture.fortified,
          ),
          testVisibleUnit(
            id: intentUnitB,
            ownerPlayerId: ready.recipient.actorPlayerId,
            coordinate: (col: 1, row: 0),
          ),
        ],
      );
}

final class UnitActionIntentMap implements MapSessionPort {
  UnitActionIntentMap(this.scene);
  MapScene scene;

  @override
  Future<MapScene> load(MapAssetPaths assets) async => scene;

  @override
  Future<void> close() async {}
}

final class UnitActionIntentSession implements UnitActionSessionPort {
  SessionStampView stamp = testSessionStamp();
  bool enabled = true;
  UnitActionKindView? infrastructureAction;
  UnitAttackOptionsView attack = const UnitAttackOptionsView.unavailable();
  final repeatedOptions = <String, UnitActionOptionsView>{};
  final queries = <UnitActionOptionsView>[];
  final commands =
      <
        ({
          int revision,
          String unitId,
          UnitActionKindView action,
          Completer<UnitActionResultView> result,
        })
      >[];

  @override
  Future<UnitActionOptionsView> unitActionOptions({
    required int expectedRevision,
    required String unitId,
  }) async {
    final options =
        repeatedOptions[unitId] ??
        testUnitActionOptions(
          stamp: stamp,
          unitId: unitId,
          enabled: enabled,
          roadAction: infrastructureAction?.affectsRoad == true
              ? infrastructureAction
              : null,
          improvementImpact: testImprovementImpact(infrastructureAction),
          attack: attack,
          hasCancelableOrder: true,
        );
    queries.add(options);
    return options;
  }

  @override
  Future<UnitActionResultView> executeUnitAction({
    required int expectedRevision,
    required String unitId,
    required UnitActionKindView action,
  }) {
    final result = Completer<UnitActionResultView>();
    commands.add((
      revision: expectedRevision,
      unitId: unitId,
      action: action,
      result: result,
    ));
    return result.future;
  }
}

final class UnitActionIntentMovement implements MovementSessionPort {
  UnitActionIntentMovement(this.readStamp);
  final SessionStampView Function() readStamp;

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) async => ReachableView(
    stamp: readStamp(),
    unitId: unitId,
    availableMovementUnits: 12,
    hasQueuedPath: false,
    tiles: const [
      ReachableTileView(
        coordinate: (col: 2, row: 0),
        costUnits: 4,
        exhaustsMovement: false,
      ),
    ],
  );

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) async => testRoutePlanView(unitId: unitId, target: target);

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) => throw StateError('Routine entry tests never execute movement.');
}
