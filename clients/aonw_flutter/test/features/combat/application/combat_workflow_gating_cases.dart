part of 'combat_workflow_test.dart';

void _gatingCases() {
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
    test('$gate blocks new preview and preview confirmation', () async {
      final h = _Harness();
      await h.acceptPreview();
      h.state = _blockGameplay(h.ready, gate);
      expect(h.workflow.canAttack(h.state), isFalse);
      h.startAttack();
      expect(h.session.attackCalls, 0);

      final unopened = _Harness();
      unopened.state = _blockGameplay(unopened.ready, gate);
      unopened.startPreview();
      expect(unopened.session.previewCalls, 0);
      expect(unopened.publications, isEmpty);
    });
  }

  test(
    'a newly pending gameplay command suppresses late preview errors',
    () async {
      final h = _Harness()..startPreview();
      h.state = _blockGameplay(h.ready, 'research');
      final preserved = h.state;
      h.previewReply.completeError(_transportError());
      await pumpEventQueue();
      expect(h.state, same(preserved));
      expect(h.diagnostics, isEmpty);
      expect(h.publications, hasLength(1));
    },
  );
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
      _replacePlayer(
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
