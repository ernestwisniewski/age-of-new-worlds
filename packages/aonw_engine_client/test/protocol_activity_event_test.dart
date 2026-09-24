import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test(
    'history keeps proposal and message terms after they leave current state',
    () {
      final proposal =
          AonwClientEvent.fromJson({
                'type': 'diplomaticProposalSent',
                'proposalId': 'proposal',
                'fromPlayerId': 'one',
                'toPlayerId': 'two',
                'kind': 'friendship',
                'expiresOnTurn': 7,
              })
              as AonwDiplomaticProposalSentEvent;
      expect(proposal.fromPlayerId, 'one');
      expect(proposal.toPlayerId, 'two');
      expect(proposal.proposalKind, AonwDiplomaticProposalKind.friendship);
      expect(proposal.expiresOnTurn, 7);
      final message =
          AonwClientEvent.fromJson({
                'type': 'diplomaticMessageSent',
                'messageId': 'message',
                'fromPlayerId': 'two',
                'toPlayerId': 'one',
                'topic': 'peacefulPraise',
                'category': 'praise',
                'expiresOnTurn': 9,
              })
              as AonwDiplomaticMessageSentEvent;
      expect(message.fromPlayerId, 'two');
      expect(message.expiresOnTurn, 9);
    },
  );

  test('history retains destroyed targets and numeric diplomatic changes', () {
    final destroyed =
        AonwClientEvent.fromJson({
              'type': 'cityDestroyed',
              'attackerUnitId': 'army',
              'target': {'type': 'city', 'cityId': 'ruins'},
            })
            as AonwCityDestroyedEvent;
    expect(destroyed.attackerUnitId, 'army');
    final score =
        AonwClientEvent.fromJson({
              'type': 'diplomaticScoreChanged',
              'playerAId': 'one',
              'playerBId': 'two',
              'delta': -17,
              'scoreAfter': -21,
              'reason': 'cityAttack',
              'sourceId': null,
            })
            as AonwDiplomaticScoreChangedEvent;
    expect(score.delta, -17);
    expect(score.scoreAfter, -21);
    expect(score.sourceId, isNull);
    expect(score.reason, AonwDiplomaticScoreChangeReason.cityAttack);
  });

  test(
    'strategic milestones preserve historical thresholds and coordinates',
    () {
      final stability =
          AonwClientEvent.fromJson({
                'type': 'stabilityBandChanged',
                'playerId': 'one',
                'previousBand': 'stable',
                'newBand': 'strained',
                'net': -8,
              })
              as AonwStabilityBandChangedEvent;
      expect(stability.net, -8);
      expect(stability.newBand.name, 'strained');
      final objective =
          AonwClientEvent.fromJson({
                'type': 'mapObjectiveSecured',
                'playerId': 'one',
                'objectiveId': 'pass',
                'objectiveType': 'strategicPass',
                'col': 3,
                'row': 2,
                'holdTurns': 7,
                'requiredHoldTurns': 7,
                'victoryPoints': 11,
                'goldPerTurn': 4,
              })
              as AonwMapObjectiveSecuredEvent;
      expect(objective.coordinate.col, 3);
      expect(objective.coordinate.row, 2);
      expect(objective.holdTurns, 7);
      expect(objective.victoryPoints, 11);
      expect(objective.goldPerTurn, 4);
      final domination =
          AonwClientEvent.fromJson({
                'type': 'dominationThresholdReached',
                'playerId': 'one',
                'controlPercent': 63.5,
                'requiredControlPercent': 60,
                'holdTurns': 2,
                'requiredHoldTurns': 5,
              })
              as AonwDominationThresholdReachedEvent;
      expect(domination.controlPercent, 63.5);
      expect(domination.requiredControlPercent, 60);
      expect(domination.requiredHoldTurns, 5);
    },
  );
}
