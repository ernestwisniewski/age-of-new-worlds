import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/match_identity_test_fixture.dart';

void main() {
  test(
    'keeps native diplomacy recipient-private saveable and replayable',
    () async {
      final session = await createAonwEngineSession();
      if (session == null) fail('The native engine session is unavailable.');
      addTearDown(session.close);
      final mapDocument = File(
        '../../content/maps/aonw2_starter/map.json',
      ).readAsStringSync();
      final opened = await session.send(
        AonwClientRequest.startMatch(
          mapDocument: mapDocument,
          scenarioDocument: _scenarioDocument,
          actorPlayerId: 'player-1',
          matchIdentity: _matchIdentity,
          fogEnabled: false,
        ),
      );
      expect(opened.isSuccess, isTrue);
      final initial = await _snapshot(session);
      expect(initial.diplomacy.relations, hasLength(2));
      await _inspectOffers(session, initial);

      final sent = (await session.send(
        AonwDiplomacyRequest.sendProposal(
          expectedRevision: initial.stamp.revision,
          targetPlayerId: 'player-2',
          kind: AonwDiplomaticProposalKind.friendship,
          proposalId: 'friendship-private',
          goldPayment: 0,
        ),
      )).require<AonwCommandResponse>().result;
      expect(sent.accepted, isTrue);
      expect(
        sent.events.single.kind,
        AonwClientEventKind.diplomaticProposalSent,
      );

      await session.send(
        AonwClientRequest.handoffActor(actorPlayerId: 'player-3'),
      );
      final observer = await _snapshot(session);
      expect(observer.diplomacy.proposals, isEmpty);

      await session.send(
        AonwClientRequest.handoffActor(actorPlayerId: 'player-2'),
      );
      final recipient = await _snapshot(session);
      expect(recipient.diplomacy.proposals.single.id, 'friendship-private');
      final responded = (await session.send(
        AonwDiplomacyRequest.respondProposal(
          expectedRevision: recipient.stamp.revision,
          proposalId: 'friendship-private',
          accepted: false,
        ),
      )).require<AonwCommandResponse>().result;
      expect(responded.accepted, isTrue);
      final answer = responded.events
          .whereType<AonwDiplomaticProposalRespondedEvent>()
          .single;
      expect(answer.proposalId, 'friendship-private');
      expect(answer.accepted, isFalse);
      expect(answer.fromPlayerId, 'player-1');
      expect(answer.toPlayerId, 'player-2');

      await session.send(
        AonwClientRequest.handoffActor(actorPlayerId: 'player-1'),
      );
      final sender = await _snapshot(session);
      final message = (await session.send(
        AonwDiplomacyRequest.sendMessage(
          expectedRevision: sender.stamp.revision,
          targetPlayerId: 'player-2',
          topic: AonwDiplomaticMessageTopic.avoidEscalation,
          messageId: 'message-private',
        ),
      )).require<AonwCommandResponse>().result;
      expect(message.accepted, isTrue);

      await session.send(
        AonwClientRequest.handoffActor(actorPlayerId: 'player-3'),
      );
      expect((await _snapshot(session)).diplomacy.messages, isEmpty);
      await session.send(
        AonwClientRequest.handoffActor(actorPlayerId: 'player-2'),
      );
      final finalSnapshot = await _snapshot(session);
      expect(finalSnapshot.diplomacy.messages.single.id, 'message-private');

      await _inspectHistory(session, finalSnapshot);

      final save = (await session.send(
        AonwClientRequest.exportSave(),
      )).require<AonwSaveExportedResponse>().document;
      final replay = (await session.send(
        AonwClientRequest.exportReplay(),
      )).require<AonwReplayExportedResponse>().document;
      final reopened = (await session.send(
        AonwClientRequest.openSave(
          mapDocument: mapDocument,
          saveDocument: save,
        ),
      )).require<AonwSaveOpenedResponse>().stamp;
      expect(reopened.stateDigest, finalSnapshot.stamp.stateDigest);
      final verified = (await session.send(
        AonwClientRequest.verifyReplay(
          mapDocument: mapDocument,
          replayDocument: replay,
        ),
      )).require<AonwReplayVerifiedResponse>().verification;
      expect(verified.entryCount, 3);
      expect(verified.finalStamp.stateDigest, finalSnapshot.stamp.stateDigest);
    },
  );
}

Future<void> _inspectOffers(
  AonwEngineSession session,
  AonwPlayerViewSnapshot initial,
) async {
  final offers =
      (await session.send(
            AonwDiplomacyRequest.tradeOffers(
              expectedRevision: initial.stamp.revision,
              counterpartPlayerId: 'player-2',
            ),
          )).require<AonwQueryResponse>().result
          as AonwResourceTradeOffersResult;
  expect(offers.counterpartPlayerId, 'player-2');
  expect(offers.maximumGoldPerTurn, isNonNegative);
  expect(offers.blockedByWar, isFalse);
  expect(
    (await _snapshot(session)).stamp.stateDigest,
    initial.stamp.stateDigest,
  );
}

Future<void> _inspectHistory(
  AonwEngineSession session,
  AonwPlayerViewSnapshot finalSnapshot,
) async {
  final history =
      (await session.send(
            AonwDiplomacyRequest.history(
              expectedRevision: finalSnapshot.stamp.revision,
              counterpartPlayerId: 'player-1',
            ),
          )).require<AonwQueryResponse>().result
          as AonwDiplomacyHistoryResult;
  expect(
    history.points.single.reason,
    AonwDiplomaticScoreChangeReason.proposalRejected,
  );
  expect(history.points.single.delta, -6);
  expect(history.currentScore, -6);
  await session.send(AonwClientRequest.handoffActor(actorPlayerId: 'player-3'));
  final otherHistory =
      (await session.send(
            AonwDiplomacyRequest.history(
              expectedRevision: finalSnapshot.stamp.revision,
              counterpartPlayerId: 'player-1',
            ),
          )).require<AonwQueryResponse>().result
          as AonwDiplomacyHistoryResult;
  expect(otherHistory.points, isEmpty);
  await session.send(AonwClientRequest.handoffActor(actorPlayerId: 'player-2'));
}

Future<AonwPlayerViewSnapshot> _snapshot(AonwEngineSession session) async =>
    (await session.send(
      AonwClientRequest.snapshot(),
    )).require<AonwSnapshotResponse>().snapshot;

final _scenarioDocument = jsonEncode(const {
  'schemaVersion': 1,
  'scenarioId': 'flutter-diplomacy-smoke',
  'mapId': 'aonw2_starter',
  'rulesetId': 'aonw-standard',
  'initialUnits': [
    {
      'id': 'unit-1',
      'ownerPlayerId': 'player-1',
      'kind': 'commander',
      'name': 'One',
      'col': 1,
      'row': 1,
    },
    {
      'id': 'unit-2',
      'ownerPlayerId': 'player-2',
      'kind': 'commander',
      'name': 'Two',
      'col': 3,
      'row': 3,
    },
    {
      'id': 'unit-3',
      'ownerPlayerId': 'player-3',
      'kind': 'commander',
      'name': 'Three',
      'col': 5,
      'row': 5,
    },
  ],
});

final _matchIdentity = testMatchIdentity(playerCount: 3);
