import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../read_model/activity_fact_view.dart';

List<ActivityFactView> activityFacts(AonwClientEvent event) =>
    _development(event) ??
    _proposals(event) ??
    _diplomacy(event) ??
    _progress(event) ??
    const [];

List<ActivityFactView>? _development(AonwClientEvent event) => switch (event) {
  AonwCityBuiltBuildingEvent(:final buildingType) => [
    _content(ActivityContentKind.building, buildingType),
  ],
  AonwCityProducedUnitEvent(:final unitType) => [
    _content(ActivityContentKind.unit, unitType),
  ],
  AonwCityBuiltWonderEvent(:final wonderType) => [
    _content(ActivityContentKind.wonder, wonderType),
  ],
  AonwWonderProductionRefundedEvent(
    :final wonderType,
    :final refundedProduction,
  ) =>
    [
      _content(ActivityContentKind.wonder, wonderType),
      ActivityNumberFact(ActivityMetric.production, refundedProduction),
    ],
  AonwTechnologyResearchedEvent(:final playerId, :final technology) => [
    ActivityPlayerFact(playerId),
    _content(ActivityContentKind.technology, technology),
  ],
  AonwWorkerCompletedJobEvent(:final completion) => [
    ActivityContentFact(ActivityContentKind.improvement, switch (completion) {
      AonwFieldImprovementCompletion(:final improvement) => improvement.name,
      AonwRoadCompletion() => 'road',
    }),
  ],
  _ => null,
};

List<ActivityFactView>? _proposals(AonwClientEvent event) => switch (event) {
  AonwDiplomaticProposalSentEvent(
    :final fromPlayerId,
    :final toPlayerId,
    :final proposalKind,
    :final expiresOnTurn,
  ) =>
    [
      ..._players(fromPlayerId, toPlayerId),
      _content(ActivityContentKind.proposal, proposalKind),
      ActivityNumberFact(ActivityMetric.expires, expiresOnTurn),
    ],
  AonwDiplomaticProposalRespondedEvent(
    :final fromPlayerId,
    :final toPlayerId,
    :final proposalKind,
    :final accepted,
  ) =>
    [
      ..._players(fromPlayerId, toPlayerId),
      _content(ActivityContentKind.proposal, proposalKind),
      ActivityDecisionFact(accepted),
    ],
  AonwDiplomaticProposalExpiredEvent(
    :final fromPlayerId,
    :final toPlayerId,
    :final proposalKind,
  ) =>
    [
      ..._players(fromPlayerId, toPlayerId),
      _content(ActivityContentKind.proposal, proposalKind),
    ],
  _ => null,
};

List<ActivityFactView>? _diplomacy(AonwClientEvent event) => switch (event) {
  AonwDiplomaticMessageSentEvent(
    :final fromPlayerId,
    :final toPlayerId,
    :final topic,
  ) =>
    [
      ..._players(fromPlayerId, toPlayerId),
      _content(ActivityContentKind.topic, topic),
    ],
  AonwDiplomaticMessageRespondedEvent(
    :final fromPlayerId,
    :final toPlayerId,
    :final response,
    :final relationDelta,
    :final relationScoreAfter,
  ) =>
    [
      ..._players(fromPlayerId, toPlayerId),
      _content(ActivityContentKind.response, response),
      ..._score(relationDelta, relationScoreAfter),
    ],
  AonwDiplomaticRelationChangedEvent(
    :final playerAId,
    :final playerBId,
    :final oldStatus,
    :final newStatus,
  ) =>
    [
      ..._players(playerAId, playerBId),
      _content(ActivityContentKind.relation, oldStatus),
      _content(ActivityContentKind.relation, newStatus),
    ],
  AonwDiplomaticScoreChangedEvent(
    :final playerAId,
    :final playerBId,
    :final delta,
    :final scoreAfter,
    :final reason,
  ) =>
    [
      ..._players(playerAId, playerBId),
      ..._score(delta, scoreAfter),
      _content(ActivityContentKind.scoreReason, reason),
    ],
  AonwDiplomaticPromiseBrokenEvent(
    :final playerAId,
    :final playerBId,
    :final delta,
    :final scoreAfter,
  ) =>
    [..._players(playerAId, playerBId), ..._score(delta, scoreAfter)],
  _ => null,
};

List<ActivityFactView>? _progress(AonwClientEvent event) => switch (event) {
  AonwPlayerResignedEvent(:final playerId) => [ActivityPlayerFact(playerId)],
  AonwPlayerKickedEvent(:final playerId) => [ActivityPlayerFact(playerId)],
  AonwPlayerTimedOutEvent(:final playerId) => [ActivityPlayerFact(playerId)],
  AonwStabilityBandChangedEvent(
    :final playerId,
    :final previousBand,
    :final newBand,
    :final net,
  ) =>
    [
      ActivityPlayerFact(playerId),
      _content(ActivityContentKind.stability, previousBand),
      _content(ActivityContentKind.stability, newBand),
      ActivityNumberFact(ActivityMetric.net, net),
    ],
  AonwMapObjectiveSecuredEvent(
    :final playerId,
    :final objectiveType,
    :final holdTurns,
    :final requiredHoldTurns,
    :final victoryPoints,
    :final goldPerTurn,
  ) =>
    [
      ActivityPlayerFact(playerId),
      _content(ActivityContentKind.objective, objectiveType),
      ActivityNumberFact(ActivityMetric.holdTurns, holdTurns),
      ActivityNumberFact(ActivityMetric.requiredHoldTurns, requiredHoldTurns),
      ActivityNumberFact(ActivityMetric.victoryPoints, victoryPoints),
      ActivityNumberFact(ActivityMetric.goldPerTurn, goldPerTurn),
    ],
  AonwDominationThresholdReachedEvent(
    :final playerId,
    :final controlPercent,
    :final requiredControlPercent,
    :final holdTurns,
    :final requiredHoldTurns,
  ) =>
    [
      ActivityPlayerFact(playerId),
      ActivityNumberFact(ActivityMetric.controlPercent, controlPercent),
      ActivityNumberFact(
        ActivityMetric.requiredControlPercent,
        requiredControlPercent,
      ),
      ActivityNumberFact(ActivityMetric.holdTurns, holdTurns),
      ActivityNumberFact(ActivityMetric.requiredHoldTurns, requiredHoldTurns),
    ],
  AonwMatchEndedEvent(:final outcome) => [
    _content(ActivityContentKind.outcome, outcome.condition),
    if (outcome.winnerPlayerId case final id?) ActivityPlayerFact(id),
  ],
  _ => null,
};

ActivityContentFact _content(ActivityContentKind kind, Enum value) =>
    ActivityContentFact(kind, value.name);
List<ActivityPlayerFact> _players(String first, String second) => [
  ActivityPlayerFact(first),
  ActivityPlayerFact(second),
];
List<ActivityNumberFact> _score(int delta, int score) => [
  ActivityNumberFact(ActivityMetric.delta, delta),
  ActivityNumberFact(ActivityMetric.score, score),
];
