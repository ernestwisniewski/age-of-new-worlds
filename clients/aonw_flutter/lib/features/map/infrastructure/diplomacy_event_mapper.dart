part of 'map_feedback_mapper.dart';

const maximumRecentDiplomacyEvents = 64;

/// Resync/open starts empty. Contacts are announced only when the authoritative
/// recipient projection adds them during an accepted command transition.
List<DiplomacyEventView> mapDiplomacyEvents({
  required AonwCommandResult command,
  required AonwPlayerViewSnapshot snapshot,
  required PlayerMapView previous,
  required MapView map,
}) {
  if (!command.accepted || command.stamp.revision == previous.stamp.revision) {
    return previous.recentDiplomacyEvents;
  }
  _validateFeedbackIdentity(command, snapshot, previous, map);
  final contacts = snapshot.diplomacy.relations
      .map((relation) => relation.counterpartPlayerId)
      .toSet();
  final known = previous.diplomacy.relations
      .map((relation) => relation.counterpartPlayerId)
      .toSet();
  final next = <DiplomacyEventView>[
    ...previous.recentDiplomacyEvents,
    for (final contact in contacts.difference(known))
      DiplomaticContactMetView((
        key: 'contact:${command.stamp.revision}:$contact',
        observedTurn: snapshot.turn,
        counterpartPlayerId: contact,
      )),
  ];
  for (var index = 0; index < command.events.length; index++) {
    final event = command.events[index];
    final pair = _diplomaticEventPair(event);
    if (pair == null) continue;
    final counterpart = _diplomaticCounterpart(
      pair,
      previous.actorPlayerId,
      contacts,
    );
    next.add(
      _diplomaticFact(event, (
        key: 'event:${command.stamp.revision}:$index',
        observedTurn: snapshot.turn,
        counterpartPlayerId: counterpart,
      )),
    );
  }
  return List.unmodifiable(
    next.length <= maximumRecentDiplomacyEvents
        ? next
        : next.sublist(next.length - maximumRecentDiplomacyEvents),
  );
}

String _diplomaticCounterpart(
  (String, String) pair,
  String actor,
  Set<String> contacts,
) {
  if (pair.$1 == pair.$2 || pair.$1 != actor && pair.$2 != actor) {
    throw const FormatException('Diplomatic event escaped its recipient.');
  }
  final counterpart = pair.$1 == actor ? pair.$2 : pair.$1;
  if (!contacts.contains(counterpart)) {
    throw const FormatException('Diplomatic event has no disclosed contact.');
  }
  return counterpart;
}

(String, String)? _diplomaticEventPair(AonwClientEvent event) =>
    switch (event) {
      AonwDiplomaticProposalRespondedEvent(
        :final fromPlayerId,
        :final toPlayerId,
      ) ||
      AonwDiplomaticProposalExpiredEvent(
        :final fromPlayerId,
        :final toPlayerId,
      ) ||
      AonwDiplomaticMessageRespondedEvent(
        :final fromPlayerId,
        :final toPlayerId,
      ) => (fromPlayerId, toPlayerId),
      AonwDiplomaticPromiseBrokenEvent(:final playerAId, :final playerBId) ||
      AonwDiplomaticRelationChangedEvent(
        :final playerAId,
        :final playerBId,
      ) => (playerAId, playerBId),
      _ => null,
    };

DiplomacyEventView _diplomaticFact(
  AonwClientEvent event,
  DiplomacyEventIdentityView identity,
) => switch (event) {
  AonwDiplomaticProposalRespondedEvent() => DiplomaticProposalAnsweredView(
    identity,
    kind: DiplomaticProposalKindView.values.byName(event.proposalKind.name),
    accepted: event.accepted,
  ),
  AonwDiplomaticProposalExpiredEvent() => DiplomaticProposalExpiredView(
    identity,
    kind: DiplomaticProposalKindView.values.byName(event.proposalKind.name),
  ),
  AonwDiplomaticMessageRespondedEvent() => DiplomaticMessageAnsweredView(
    identity,
    topic: DiplomaticMessageTopicView.values.byName(event.topic.name),
    response: DiplomaticMessageResponseView.values.byName(event.response.name),
    delta: event.relationDelta,
    scoreAfter: event.relationScoreAfter,
    promiseDueTurn: event.promiseDueTurn,
  ),
  AonwDiplomaticPromiseBrokenEvent() => DiplomaticPromiseBrokenView(
    identity,
    delta: event.delta,
    scoreAfter: event.scoreAfter,
  ),
  AonwDiplomaticRelationChangedEvent() => DiplomaticRelationChangedView(
    identity,
    oldStatus: DiplomaticRelationStatusView.values.byName(event.oldStatus.name),
    newStatus: DiplomaticRelationStatusView.values.byName(event.newStatus.name),
    reason: DiplomaticRelationChangeReasonView.values.byName(event.reason.name),
    expiresOnTurn: event.expiresOnTurn,
  ),
  _ => throw const FormatException('Unsupported diplomatic fact.'),
};
