import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/local_game/application/local_handoff_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/read_model/map_command_frame_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/application/research_state.dart';
import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'unit_logistics_workflow_fixture.dart';

void main() {
  for (final gate in [
    'ai-resolving',
    'ai-running',
    'ai-failed',
    'handoff',
    'turn',
    'research',
    'diplomacy',
    'movement',
    'unit-action',
    'historical-frame',
    'submitted',
    'finished',
    'terminal',
  ]) {
    test('$gate blocks logistics options and command entry points', () {
      final fixture = LogisticsWorkflowFixture()..readyOptions();
      fixture.state = _blockGameplay(fixture.state, gate);
      fixture.execute();
      fixture.load();
      expect(fixture.session.commands, isEmpty);
      expect(fixture.session.queries, isEmpty);
      expect(fixture.published, isEmpty);
    });
    test('synchronous $gate publication blocks logistics transport', () async {
      final command = LogisticsWorkflowFixture()..readyOptions();
      command.afterPublication = (state) =>
          command.state = _blockGameplay(state, gate);
      command.execute();
      final query = LogisticsWorkflowFixture();
      query.afterPublication = (state) =>
          query.state = _blockGameplay(state, gate);
      query.load();
      await pumpEventQueue();
      expect(command.session.commands, isEmpty);
      expect(query.session.queries, isEmpty);
    });
  }
}

GameSessionReady _blockGameplay(GameSessionReady state, String gate) {
  if (gate.startsWith('ai-')) return _blockAiGameplay(state, gate);
  if (const ['submitted', 'finished', 'terminal'].contains(gate)) {
    return _blockTurnGameplay(state, gate);
  }
  return _blockPendingGameplay(state, gate);
}

GameSessionReady _blockAiGameplay(GameSessionReady state, String gate) =>
    state.withLocalAiTurn(switch (gate) {
      'ai-resolving' => const LocalAiTurnState.resolving(),
      'ai-running' => const LocalAiTurnState.running('enemy'),
      'ai-failed' => const LocalAiTurnState.failed(
        LocalAiTurnFailureViewCode.incomplete,
      ),
      _ => throw ArgumentError(gate),
    });

GameSessionReady _blockPendingGameplay(GameSessionReady state, String gate) =>
    switch (gate) {
      'handoff' => state.withLocalHandoff(
        const LocalHandoffState.awaitingConfirmation(
          playerId: 'preview-player',
          playerName: 'Player',
        ),
      ),
      'turn' => state.withTurnAction(const TurnActionState(inFlight: true)),
      'research' => state.withResearch(
        const ResearchState(cancellingSelection: true),
      ),
      'diplomacy' => state.withDiplomacy(
        const DiplomacyState(inFlightAction: DeclareWarActionView('enemy')),
      ),
      'movement' => state.withInteraction(
        state.interaction.copyWith(movementPending: true),
      ),
      'unit-action' => state.withInteraction(
        state.interaction.copyWith(
          actionDeck: const ActionDeckViewState(
            unitId: 'attacker',
            inFlightAction: UnitActionKindView.skip,
          ),
        ),
      ),
      'historical-frame' => GameSessionReady(
        scene: state.scene,
        interaction: state.interaction,
        turnPresentations: state.turnPresentations,
        turnAction: state.turnAction,
        research: state.research,
        diplomacy: state.diplomacy,
        localAiTurn: state.localAiTurn,
        localHandoff: state.localHandoff,
        localSave: state.localSave,
        commandFrame: MapCommandFrameView(player: state.recipient),
      ),
      _ => throw ArgumentError(gate),
    };

GameSessionReady _blockTurnGameplay(GameSessionReady state, String gate) =>
    state.withRecipient(
      _withTurn(
        state.recipient,
        turnView: RecipientTurnView(
          canEndTurn: false,
          number: 1,
          ownState: gate == 'finished'
              ? RecipientTurnStateView.finished
              : RecipientTurnStateView.active,
          ownSubmitted: gate == 'submitted',
          requiredSubmissionCount: 1,
          submittedCount: gate == 'submitted' ? 1 : 0,
          pendingAction: null,
          outcome: GameOutcomeView(
            condition: gate == 'terminal'
                ? GameOutcomeConditionView.draw
                : GameOutcomeConditionView.ongoing,
            winnerPlayerId: null,
            scoreByPlayerId: const {},
          ),
        ),
      ),
    );

PlayerMapView _withTurn(
  PlayerMapView player, {
  required RecipientTurnView turnView,
}) => PlayerMapView(
  actorPlayerId: player.actorPlayerId,
  stamp: player.stamp,
  turnMode: player.turnMode,
  participants: player.participants,
  fog: player.fog,
  economy: player.economy,
  research: player.research,
  victory: player.victory,
  turnView: turnView,
  diplomacy: player.diplomacy,
  units: player.units,
  cities: player.cities,
);
