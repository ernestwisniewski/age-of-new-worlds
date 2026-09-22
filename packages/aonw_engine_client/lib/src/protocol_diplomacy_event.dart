part of 'protocol_event.dart';

final class AonwDiplomaticProposalRespondedEvent extends AonwClientEvent {
  const AonwDiplomaticProposalRespondedEvent({
    required this.proposalId,
    required this.fromPlayerId,
    required this.toPlayerId,
    required this.proposalKind,
    required this.accepted,
  }) : super(AonwClientEventKind.diplomaticProposalResponded);

  final String proposalId;
  final String fromPlayerId;
  final String toPlayerId;
  final AonwDiplomaticProposalKind proposalKind;
  final bool accepted;
}

final class AonwDiplomaticProposalExpiredEvent extends AonwClientEvent {
  const AonwDiplomaticProposalExpiredEvent({
    required this.proposalId,
    required this.fromPlayerId,
    required this.toPlayerId,
    required this.proposalKind,
  }) : super(AonwClientEventKind.diplomaticProposalExpired);

  final String proposalId;
  final String fromPlayerId;
  final String toPlayerId;
  final AonwDiplomaticProposalKind proposalKind;
}

final class AonwDiplomaticMessageRespondedEvent extends AonwClientEvent {
  const AonwDiplomaticMessageRespondedEvent({
    required this.messageId,
    required this.fromPlayerId,
    required this.toPlayerId,
    required this.topic,
    required this.response,
    required this.relationDelta,
    required this.relationScoreAfter,
    required this.promiseDueTurn,
  }) : super(AonwClientEventKind.diplomaticMessageResponded);

  final String messageId;
  final String fromPlayerId;
  final String toPlayerId;
  final AonwDiplomaticMessageTopic topic;
  final AonwDiplomaticMessageResponse response;
  final int relationDelta;
  final int relationScoreAfter;
  final int? promiseDueTurn;
}

final class AonwDiplomaticPromiseBrokenEvent extends AonwClientEvent {
  const AonwDiplomaticPromiseBrokenEvent({
    required this.messageId,
    required this.playerAId,
    required this.playerBId,
    required this.delta,
    required this.scoreAfter,
  }) : super(AonwClientEventKind.diplomaticPromiseBroken);

  final String messageId;
  final String playerAId;
  final String playerBId;
  final int delta;
  final int scoreAfter;
}

final class AonwDiplomaticRelationChangedEvent extends AonwClientEvent {
  const AonwDiplomaticRelationChangedEvent({
    required this.playerAId,
    required this.playerBId,
    required this.oldStatus,
    required this.newStatus,
    required this.reason,
    required this.expiresOnTurn,
  }) : super(AonwClientEventKind.diplomaticRelationChanged);

  final String playerAId;
  final String playerBId;
  final AonwDiplomaticRelationStatus oldStatus;
  final AonwDiplomaticRelationStatus newStatus;
  final AonwDiplomaticRelationChangeReason reason;
  final int? expiresOnTurn;
}

AonwClientEvent? _diplomacyEvent(
  Map<String, Object?> value,
  AonwClientEventKind kind,
) => switch (kind) {
  AonwClientEventKind.diplomaticProposalResponded =>
    AonwDiplomaticProposalRespondedEvent(
      proposalId: readString(value['proposalId'], 'proposalId'),
      fromPlayerId: readString(value['fromPlayerId'], 'fromPlayerId'),
      toPlayerId: readString(value['toPlayerId'], 'toPlayerId'),
      proposalKind: AonwDiplomaticProposalKind.fromJson(value['kind']),
      accepted: readBool(value['accepted'], 'accepted'),
    ),
  AonwClientEventKind.diplomaticProposalExpired =>
    AonwDiplomaticProposalExpiredEvent(
      proposalId: readString(value['proposalId'], 'proposalId'),
      fromPlayerId: readString(value['fromPlayerId'], 'fromPlayerId'),
      toPlayerId: readString(value['toPlayerId'], 'toPlayerId'),
      proposalKind: AonwDiplomaticProposalKind.fromJson(value['kind']),
    ),
  AonwClientEventKind.diplomaticMessageResponded =>
    AonwDiplomaticMessageRespondedEvent(
      messageId: readString(value['messageId'], 'messageId'),
      fromPlayerId: readString(value['fromPlayerId'], 'fromPlayerId'),
      toPlayerId: readString(value['toPlayerId'], 'toPlayerId'),
      topic: AonwDiplomaticMessageTopic.fromJson(value['topic']),
      response: AonwDiplomaticMessageResponse.fromJson(value['response']),
      relationDelta: readInt(value['relationDelta'], 'relationDelta'),
      relationScoreAfter: readInt(
        value['relationScoreAfter'],
        'relationScoreAfter',
      ),
      promiseDueTurn: value['promiseDueTurn'] == null
          ? null
          : readUnsigned(value['promiseDueTurn'], 'promiseDueTurn'),
    ),
  AonwClientEventKind.diplomaticPromiseBroken =>
    AonwDiplomaticPromiseBrokenEvent(
      messageId: readString(value['messageId'], 'messageId'),
      playerAId: readString(value['playerAId'], 'playerAId'),
      playerBId: readString(value['playerBId'], 'playerBId'),
      delta: readInt(value['delta'], 'delta'),
      scoreAfter: readInt(value['scoreAfter'], 'scoreAfter'),
    ),
  AonwClientEventKind.diplomaticRelationChanged =>
    AonwDiplomaticRelationChangedEvent(
      playerAId: readString(value['playerAId'], 'playerAId'),
      playerBId: readString(value['playerBId'], 'playerBId'),
      oldStatus: AonwDiplomaticRelationStatus.fromJson(value['oldStatus']),
      newStatus: AonwDiplomaticRelationStatus.fromJson(value['newStatus']),
      reason: AonwDiplomaticRelationChangeReason.fromJson(value['reason']),
      expiresOnTurn: value['expiresOnTurn'] == null
          ? null
          : readUnsigned(value['expiresOnTurn'], 'expiresOnTurn'),
    ),
  _ => null,
};
