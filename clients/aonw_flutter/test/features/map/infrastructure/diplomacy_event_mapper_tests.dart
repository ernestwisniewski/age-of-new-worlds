part of 'map_feedback_mapper_test.dart';

void diplomacyEventMapperTests() {
  const answered = AonwDiplomaticMessageRespondedEvent(
    messageId: 'm',
    fromPlayerId: 'preview-player',
    toPlayerId: 'other',
    topic: AonwDiplomaticMessageTopic.commonEnemy,
    response: AonwDiplomaticMessageResponse.conciliatory,
    relationDelta: 17,
    relationScoreAfter: 92,
    promiseDueTurn: 6,
  );
  const contacts = AonwPlayerDiplomacyView(
    relations: [
      AonwPlayerDiplomaticRelationView(
        counterpartPlayerId: 'other',
        status: AonwDiplomaticRelationStatus.neutral,
        relationScore: 92,
        statusExpiresOnTurn: null,
        lastChangedTurn: null,
        lastChangeReason: null,
      ),
    ],
    proposals: [],
    messages: [],
    resourceTradeAgreements: [],
  );
  test(
    'announces new projected contact then copies accepted facts in order',
    () {
      final before = feedbackSnapshot();
      final snapshot = _snapshot(diplomacy: contacts, unitOwner: 'other');
      final facts = mapDiplomacyEvents(
        command: _command(snapshot, [answered]),
        snapshot: snapshot,
        previous: before.player,
        map: before.map,
      );
      expect(facts.first, isA<DiplomaticContactMetView>());
      expect(facts.first.identity.counterpartPlayerId, 'other');
      expect(facts.last.identity.key, 'event:1:0');
      final response = facts.last as DiplomaticMessageAnsweredView;
      expect(response.delta, 17);
      expect(response.scoreAfter, 92);
      expect(response.promiseDueTurn, 6);
      final player = const PlayerMapViewMapper().fromWire(
        snapshot,
        map: before.map,
        actorPlayerId: before.player.actorPlayerId,
        recentDiplomacyEvents: facts,
      );
      expect(player.recentDiplomacyEvents, facts);
      expect(
        () => player.recentDiplomacyEvents.clear(),
        throwsUnsupportedError,
      );
      final next = _snapshot(
        revision: 2,
        diplomacy: contacts,
        unitOwner: 'other',
      );
      expect(
        mapDiplomacyEvents(
          command: _command(next, []),
          snapshot: next,
          previous: player,
          map: before.map,
        ),
        facts,
      );
      expect(
        const PlayerMapViewMapper()
            .fromWire(
              snapshot,
              map: before.map,
              actorPlayerId: before.player.actorPlayerId,
            )
            .recentDiplomacyEvents,
        isEmpty,
      );
    },
  );
  test(
    'rejects foreign pairs unknown contacts and discontinuous revisions',
    () {
      final before = feedbackSnapshot();
      final snapshot = _snapshot(diplomacy: contacts);
      const foreign = AonwDiplomaticPromiseBrokenEvent(
        messageId: 'foreign',
        playerAId: 'other',
        playerBId: 'third',
        delta: -5,
        scoreAfter: 0,
      );
      expect(
        () => mapDiplomacyEvents(
          command: _command(snapshot, [foreign]),
          snapshot: snapshot,
          previous: before.player,
          map: before.map,
        ),
        throwsFormatException,
      );
      final unknown = _snapshot();
      expect(
        () => mapDiplomacyEvents(
          command: _command(unknown, [answered]),
          snapshot: unknown,
          previous: before.player,
          map: before.map,
        ),
        throwsFormatException,
      );
      final stale = _snapshot(revision: 2, diplomacy: contacts);
      expect(
        () => mapDiplomacyEvents(
          command: _command(stale, [answered]),
          snapshot: stale,
          previous: before.player,
          map: before.map,
        ),
        throwsFormatException,
      );
      expect(
        mapDiplomacyEvents(
          command: _command(snapshot, [answered], accepted: false),
          snapshot: snapshot,
          previous: before.player,
          map: before.map,
        ),
        isEmpty,
      );
    },
  );
  test('bounds passive evidence and does not replay a repeated revision', () {
    final before = feedbackSnapshot();
    final snapshot = _snapshot(diplomacy: contacts, unitOwner: 'other');
    final facts = mapDiplomacyEvents(
      command: _command(snapshot, List.filled(70, answered)),
      snapshot: snapshot,
      previous: before.player,
      map: before.map,
    );
    expect(facts, hasLength(maximumRecentDiplomacyEvents));
    expect(facts.first.identity.key, 'event:1:6');
    expect(facts.last.identity.key, 'event:1:69');
    final player = const PlayerMapViewMapper().fromWire(
      snapshot,
      map: before.map,
      actorPlayerId: before.player.actorPlayerId,
      recentDiplomacyEvents: facts,
    );
    expect(
      mapDiplomacyEvents(
        command: _command(snapshot, [answered]),
        snapshot: snapshot,
        previous: player,
        map: before.map,
      ),
      same(player.recentDiplomacyEvents),
    );
  });
}
