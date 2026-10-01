import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/application/unit_action_workflow.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_command_runner.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_session_port.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';

import '../../../support/map_test_fixture.dart';

final class UnitActionCommandScopeFixture {
  UnitActionCommandScopeFixture() {
    workflow = UnitActionWorkflow(
      runner: UnitActionCommandRunner(
        session: session,
        diagnosticReporter: (code, _, _) => diagnostics.add(code),
      ),
    );
    select();
  }

  final session = DeferredRoutineActionSession();
  late final UnitActionWorkflow workflow;
  GameSessionReady state = GameSessionReady.initial(
    testMapScene(
      units: [
        testVisibleUnit(),
        testVisibleUnit(id: 'unit-b'),
      ],
    ),
  );
  Object scope = Object();
  bool disposed = false;
  final publications = <GameSessionReady>[];
  final diagnostics = <String>[];
  final refreshedUnits = <String>[];
  void Function(GameSessionReady)? afterPublication;

  void select([String unitId = 'preview-commander']) {
    state = state.withInteraction(
      MapInteractionState(
        selected: (col: 0, row: 0),
        selectedUnitId: unitId,
        actionDeck: ActionDeckViewState(
          unitId: unitId,
          options: testUnitActionOptions(
            unitId: unitId,
            stamp: state.recipient.stamp,
          ),
        ),
      ),
    );
  }

  void execute() => workflow.execute(
    action: UnitActionKindView.skip,
    readState: () => state,
    publish: (value) {
      state = value;
      publications.add(value);
      afterPublication?.call(value);
    },
    isDisposed: () => disposed,
    onSelectionRetained: refreshedUnits.add,
    readScope: () => scope,
  );

  PlayerMapView recipient({
    SessionStampView? stamp,
    String actor = 'preview-player',
  }) => PlayerMapView.preview(
    actorPlayerId: actor,
    stamp: stamp ?? testSessionStamp(revision: 1, stateDigest: 'd' * 64),
    turn: 1,
    pendingAction: null,
    units: [
      testVisibleUnit(ownerPlayerId: actor, movementUnits: 0),
      testVisibleUnit(id: 'unit-b', ownerPlayerId: actor),
    ],
  );

  UnitActionResultView accepted({PlayerMapView? player}) =>
      UnitActionResultView.accepted(
        action: UnitActionKindView.skip,
        unitId: 'preview-commander',
        player: player ?? recipient(),
      );

  UnitActionResultView get rejected => const UnitActionResultView.rejected(
    action: UnitActionKindView.skip,
    unitId: 'preview-commander',
    code: UnitActionRejectionCodeView.unitBusy,
  );
}

final class DeferredRoutineActionSession implements UnitActionSessionPort {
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
  }) async => testUnitActionOptions(
    unitId: unitId,
    stamp: testSessionStamp(revision: expectedRevision),
  );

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
