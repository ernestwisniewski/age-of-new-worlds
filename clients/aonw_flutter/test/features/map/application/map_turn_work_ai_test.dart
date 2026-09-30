import 'dart:async';

import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_session_port.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/read_model/map_command_frame_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_activity_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_command_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  test(
    'turn work suspends for historical AI frames and resumes at the final state',
    () async {
      final h = _AiHarness();
      addTearDown(h.controller.dispose);
      await h.start();
      expect(h.ready.turnAction.pendingWork.view?.stamp.revision, 0);
      h.controller.endTurn();
      await pumpEventQueue();
      for (var revision = 2; revision <= 4; revision++) {
        expect(h.ready.recipient.stamp.revision, revision);
        expect(h.ready.localAiTurn.inFlight, isTrue);
        expect(h.ready.commandFrame, isNotNull);
        expect(h.ready.turnAction.pendingWork.view, isNull);
        expect(h.ready.turnAction.pendingWork.loading, isFalse);
        expect(h.ready.turnAction.pendingWork.failure, isNull);
        expect(h.session.pendingTurnActionsRevisions, [0]);
        h.gates.last.complete();
        await pumpEventQueue();
      }
      expect(h.ready.localAiTurn.phase, LocalAiTurnPhase.idle);
      expect(h.ready.commandFrame, isNull);
      expect(h.session.pendingTurnActionsRevisions, [0, 4]);
      expect(h.ready.turnAction.pendingWork.view?.stamp.revision, 4);
      expect(h.ready.turnAction.pendingWork.failure, isNull);
      expect(h.gates, hasLength(3));
      expect(h.diagnostics, isEmpty);
    },
  );

  test(
    'an incomplete AI turn keeps work suppressed while gameplay is blocked',
    () async {
      final h = _AiHarness(completedTurn: false, withFrames: false);
      addTearDown(h.controller.dispose);
      await h.start();
      h.controller.endTurn();
      await pumpEventQueue();
      expect(h.ready.recipient.stamp.revision, 4);
      expect(h.ready.localAiTurn.phase, LocalAiTurnPhase.failed);
      expect(
        h.ready.localAiTurn.failure,
        LocalAiTurnFailureViewCode.incomplete,
      );
      expect(h.ready.localAiTurn.blocksGameplay, isTrue);
      expect(h.ready.turnAction.pendingWork.view, isNull);
      expect(h.ready.turnAction.pendingWork.loading, isFalse);
      expect(h.session.pendingTurnActionsRevisions, [0]);
    },
  );

  test('a failed AI resync cannot load actionable human work', () async {
    final h = _AiHarness(
      aiFailure: LocalGameSessionException(
        code: 'ai_failed',
        message: 'AI turn did not complete.',
        resyncedPlayer: _player(4),
      ),
    );
    addTearDown(h.controller.dispose);
    await h.start();
    h.controller.endTurn();
    await pumpEventQueue();
    expect(h.ready.recipient.stamp.revision, 4);
    expect(h.ready.localAiTurn.phase, LocalAiTurnPhase.failed);
    expect(h.ready.commandFrame, isNull);
    expect(h.ready.turnAction.pendingWork.view, isNull);
    expect(h.ready.turnAction.pendingWork.loading, isFalse);
    expect(h.session.pendingTurnActionsRevisions, [0]);
  });

  test(
    'a late pre-AI read cannot repopulate work during frame playback',
    () async {
      final initialRead = Completer<PendingTurnActionsView>();
      final h = _AiHarness(initialRead: initialRead);
      addTearDown(h.controller.dispose);
      await h.start();
      expect(h.ready.turnAction.pendingWork.loading, isTrue);
      h.controller.endTurn();
      await pumpEventQueue();
      expect(h.ready.recipient.stamp.revision, 2);
      initialRead.complete(_work(0));
      await pumpEventQueue();
      expect(h.ready.turnAction.pendingWork.view, isNull);
      expect(h.ready.turnAction.pendingWork.loading, isFalse);
      expect(h.ready.turnAction.pendingWork.failure, isNull);
      expect(h.session.pendingTurnActionsRevisions, [0]);
      for (var frame = 0; frame < 3; frame++) {
        h.gates.last.complete();
        await pumpEventQueue();
      }
      expect(h.ready.localAiTurn.phase, LocalAiTurnPhase.idle);
      expect(h.ready.turnAction.pendingWork.view?.stamp.revision, 4);
      expect(h.session.pendingTurnActionsRevisions, [0, 4]);
      expect(h.diagnostics, isEmpty);
    },
  );
}

final class _AiHarness {
  _AiHarness({
    bool completedTurn = true,
    bool withFrames = true,
    LocalGameSessionException? aiFailure,
    Completer<PendingTurnActionsView>? initialRead,
  }) {
    session = FakeGameSession.success(
      testMapScene().withPlayer(_player(0)),
      turnResult: TurnCommandResultView.accepted(
        player: _player(1),
        activities: const [],
        evidence: TurnKernelEvidenceView(
          processors: const [],
          foundedCityIds: const [],
          combatExecutionCount: 0,
          resetUnitIds: const [],
          movementExecutionCount: 0,
          invalidatedOrderUnitIds: const [],
          finishedAutoExploreUnitIds: const [],
        ),
      ),
      aiTurnFailure: aiFailure,
      aiTurnResults: [
        LocalAiTurnExecutionView(
          aiPlayerId: 'player-2',
          executedCommands: 3,
          completedTurn: completedTurn,
          player: _player(4),
          frames: [
            if (withFrames)
              for (var revision = 2; revision <= 4; revision++)
                MapCommandFrameView(player: _player(revision)),
          ],
        ),
      ],
    );
    session.pendingTurnActionsHandler = (revision) async {
      if (revision == 0 && initialRead != null) return initialRead.future;
      // The runtime retains its final state before historical frames are replayed.
      if (revision != 0 && revision != 4) {
        throw StateError('Historical revision $revision cannot be queried.');
      }
      return _work(revision);
    };
    controller = MapCoordinator(
      capabilities: testGameSessionCapabilities(session),
      diagnosticReporter: (code, error, stack) => diagnostics.add(code),
    );
    controller.waitForCommandEffects = () {
      final gate = Completer<void>();
      gates.add(gate);
      return gate.future;
    };
  }

  late final FakeGameSession session;
  late final MapCoordinator controller;
  final gates = <Completer<void>>[];
  final diagnostics = <String>[];
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> start() async {
    await controller.startLocalMatch(_entry, _setup());
    await pumpEventQueue();
  }
}

PlayerMapView _player(int revision) => PlayerMapView.preview(
  actorPlayerId: 'player-1',
  stamp: testSessionStamp(
    revision: revision,
    stateDigest: '$revision'.padLeft(64, 'a'),
  ),
  turn: revision == 4 ? 2 : 1,
  pendingAction: null,
  units: const [],
);

PendingTurnActionsView _work(int revision) => PendingTurnActionsView(
  stamp: _player(revision).stamp,
  actorPlayerId: 'player-1',
  canActivate: true,
  actions: const [PendingResearchTurnActionView()],
);

const _entry = LocalGameCatalogEntryView(
  id: LocalGameScenarioView.starterDuel,
  mapId: 'map',
  rulesetId: 'ruleset',
  columns: 7,
  rows: 7,
  maximumPlayers: 2,
  assets: MapAssetPaths(
    document: 'map',
    bundleManifest: 'manifest',
    scenarioDocument: 'scenario',
    actorPlayerId: 'player-1',
  ),
  participantIds: ['player-1', 'player-2'],
);

LocalMatchSetupView _setup() => LocalMatchSetupView(
  assets: _entry.assets,
  participants: [
    LocalParticipantSetupView(
      id: 'player-1',
      name: 'Player',
      colorValue: 1,
      country: LocalPlayerCountryView.poland,
      control: LocalPlayerControlView.human,
    ),
    LocalParticipantSetupView(
      id: 'player-2',
      name: 'AI',
      colorValue: 2,
      country: LocalPlayerCountryView.japan,
      control: LocalPlayerControlView.ai,
      ai: const LocalAiProfileView(seed: 7),
    ),
  ],
  fogEnabled: true,
);
