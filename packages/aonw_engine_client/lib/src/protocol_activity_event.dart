part of 'protocol_event.dart';

final class AonwCityDestroyedEvent extends AonwClientEvent {
  const AonwCityDestroyedEvent({
    required this.attackerUnitId,
    required this.target,
  }) : super(AonwClientEventKind.cityDestroyed);
  final String attackerUnitId;
  final AonwCombatTarget target;
}

final class AonwDiplomaticScoreChangedEvent extends AonwClientEvent {
  const AonwDiplomaticScoreChangedEvent({
    required this.playerAId,
    required this.playerBId,
    required this.delta,
    required this.scoreAfter,
    required this.reason,
    required this.sourceId,
  }) : super(AonwClientEventKind.diplomaticScoreChanged);
  final String playerAId;
  final String playerBId;
  final int delta;
  final int scoreAfter;
  final AonwDiplomaticScoreChangeReason reason;
  final String? sourceId;
}

final class AonwDiplomaticProposalSentEvent extends AonwClientEvent {
  const AonwDiplomaticProposalSentEvent({
    required this.proposalId,
    required this.fromPlayerId,
    required this.toPlayerId,
    required this.proposalKind,
    required this.expiresOnTurn,
  }) : super(AonwClientEventKind.diplomaticProposalSent);
  final String proposalId;
  final String fromPlayerId;
  final String toPlayerId;
  final AonwDiplomaticProposalKind proposalKind;
  final int expiresOnTurn;
}

final class AonwDiplomaticMessageSentEvent extends AonwClientEvent {
  const AonwDiplomaticMessageSentEvent({
    required this.messageId,
    required this.fromPlayerId,
    required this.toPlayerId,
    required this.topic,
    required this.category,
    required this.expiresOnTurn,
  }) : super(AonwClientEventKind.diplomaticMessageSent);
  final String messageId;
  final String fromPlayerId;
  final String toPlayerId;
  final AonwDiplomaticMessageTopic topic;
  final AonwDiplomaticMessageCategory category;
  final int expiresOnTurn;
}

final class AonwStabilityBandChangedEvent extends AonwClientEvent {
  const AonwStabilityBandChangedEvent({
    required this.playerId,
    required this.previousBand,
    required this.newBand,
    required this.net,
  }) : super(AonwClientEventKind.stabilityBandChanged);
  final String playerId;
  final AonwStabilityBand previousBand;
  final AonwStabilityBand newBand;
  final int net;
}

final class AonwMapObjectiveSecuredEvent extends AonwClientEvent {
  const AonwMapObjectiveSecuredEvent({
    required this.playerId,
    required this.objectiveId,
    required this.objectiveType,
    required this.coordinate,
    required this.holdTurns,
    required this.requiredHoldTurns,
    required this.victoryPoints,
    required this.goldPerTurn,
  }) : super(AonwClientEventKind.mapObjectiveSecured);
  final String playerId;
  final String objectiveId;
  final AonwMapObjectiveType objectiveType;
  final AonwCoordinate coordinate;
  final int holdTurns;
  final int requiredHoldTurns;
  final int victoryPoints;
  final int goldPerTurn;
}

final class AonwDominationThresholdReachedEvent extends AonwClientEvent {
  const AonwDominationThresholdReachedEvent({
    required this.playerId,
    required this.controlPercent,
    required this.requiredControlPercent,
    required this.holdTurns,
    required this.requiredHoldTurns,
  }) : super(AonwClientEventKind.dominationThresholdReached);
  final String playerId;
  final double controlPercent;
  final double requiredControlPercent;
  final int holdTurns;
  final int requiredHoldTurns;
}

AonwClientEvent? _activityEvent(
  Map<String, Object?> value,
  AonwClientEventKind kind,
) => switch (kind) {
  AonwClientEventKind.cityDestroyed => AonwCityDestroyedEvent(
    attackerUnitId: readString(value['attackerUnitId'], 'attackerUnitId'),
    target: AonwCombatTarget.fromJson(value['target']),
  ),
  AonwClientEventKind.diplomaticScoreChanged => AonwDiplomaticScoreChangedEvent(
    playerAId: readString(value['playerAId'], 'playerAId'),
    playerBId: readString(value['playerBId'], 'playerBId'),
    delta: readInt(value['delta'], 'delta'),
    scoreAfter: readInt(value['scoreAfter'], 'scoreAfter'),
    reason: AonwDiplomaticScoreChangeReason.fromJson(value['reason']),
    sourceId: readNullableString(value['sourceId'], 'sourceId'),
  ),
  AonwClientEventKind.diplomaticProposalSent => AonwDiplomaticProposalSentEvent(
    proposalId: readString(value['proposalId'], 'proposalId'),
    fromPlayerId: readString(value['fromPlayerId'], 'fromPlayerId'),
    toPlayerId: readString(value['toPlayerId'], 'toPlayerId'),
    proposalKind: AonwDiplomaticProposalKind.fromJson(value['kind']),
    expiresOnTurn: readInt(value['expiresOnTurn'], 'expiresOnTurn'),
  ),
  AonwClientEventKind.diplomaticMessageSent => AonwDiplomaticMessageSentEvent(
    messageId: readString(value['messageId'], 'messageId'),
    fromPlayerId: readString(value['fromPlayerId'], 'fromPlayerId'),
    toPlayerId: readString(value['toPlayerId'], 'toPlayerId'),
    topic: AonwDiplomaticMessageTopic.fromJson(value['topic']),
    category: AonwDiplomaticMessageCategory.fromJson(value['category']),
    expiresOnTurn: readInt(value['expiresOnTurn'], 'expiresOnTurn'),
  ),
  _ => _strategicActivity(value, kind),
};

AonwClientEvent? _strategicActivity(
  Map<String, Object?> value,
  AonwClientEventKind kind,
) => switch (kind) {
  AonwClientEventKind.stabilityBandChanged => AonwStabilityBandChangedEvent(
    playerId: readString(value['playerId'], 'playerId'),
    previousBand: AonwStabilityBand.fromJson(value['previousBand']),
    newBand: AonwStabilityBand.fromJson(value['newBand']),
    net: readInt(value['net'], 'net'),
  ),
  AonwClientEventKind.mapObjectiveSecured => AonwMapObjectiveSecuredEvent(
    playerId: readString(value['playerId'], 'playerId'),
    objectiveId: readString(value['objectiveId'], 'objectiveId'),
    objectiveType: AonwMapObjectiveType.fromJson(value['objectiveType']),
    coordinate: AonwCoordinate(
      col: readInt(value['col'], 'col'),
      row: readInt(value['row'], 'row'),
    ),
    holdTurns: readInt(value['holdTurns'], 'holdTurns'),
    requiredHoldTurns: readInt(value['requiredHoldTurns'], 'requiredHoldTurns'),
    victoryPoints: readInt(value['victoryPoints'], 'victoryPoints'),
    goldPerTurn: readInt(value['goldPerTurn'], 'goldPerTurn'),
  ),
  AonwClientEventKind.dominationThresholdReached =>
    AonwDominationThresholdReachedEvent(
      playerId: readString(value['playerId'], 'playerId'),
      controlPercent: (value['controlPercent']! as num).toDouble(),
      requiredControlPercent: (value['requiredControlPercent']! as num)
          .toDouble(),
      holdTurns: readInt(value['holdTurns'], 'holdTurns'),
      requiredHoldTurns: readInt(
        value['requiredHoldTurns'],
        'requiredHoldTurns',
      ),
    ),
  _ => null,
};
