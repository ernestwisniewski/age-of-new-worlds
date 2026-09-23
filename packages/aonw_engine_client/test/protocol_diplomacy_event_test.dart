import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test(
    'retains typed bilateral diplomatic evidence without recalculating it',
    () {
      final proposal =
          AonwClientEvent.fromJson(
                _proposal('diplomaticProposalResponded', {'accepted': false}),
              )
              as AonwDiplomaticProposalRespondedEvent;
      expect(proposal.fromPlayerId, 'a');
      expect(proposal.toPlayerId, 'b');
      expect(proposal.proposalId, 'proposal');
      expect(proposal.proposalKind, AonwDiplomaticProposalKind.truce);
      expect(proposal.accepted, isFalse);
      final expired =
          AonwClientEvent.fromJson(_proposal('diplomaticProposalExpired', {}))
              as AonwDiplomaticProposalExpiredEvent;
      expect(expired.proposalId, proposal.proposalId);
      final message =
          AonwClientEvent.fromJson(_message)
              as AonwDiplomaticMessageRespondedEvent;
      expect(message.response, AonwDiplomaticMessageResponse.conciliatory);
      expect(message.relationDelta, -4);
      expect(message.relationScoreAfter, 37);
      expect(message.promiseDueTurn, 8);
      final promise =
          AonwClientEvent.fromJson({
                'type': 'diplomaticPromiseBroken',
                'messageId': 'message',
                'playerAId': 'a',
                'playerBId': 'b',
                'delta': -3,
                'scoreAfter': 34,
              })
              as AonwDiplomaticPromiseBrokenEvent;
      expect(promise.delta, -3);
      expect(promise.scoreAfter, 34);
      final relation =
          AonwClientEvent.fromJson(_relation)
              as AonwDiplomaticRelationChangedEvent;
      expect(relation.oldStatus, AonwDiplomaticRelationStatus.neutral);
      expect(relation.newStatus, AonwDiplomaticRelationStatus.truce);
      expect(
        relation.reason,
        AonwDiplomaticRelationChangeReason.proposalAccepted,
      );
      expect(relation.expiresOnTurn, 12);
    },
  );
  test(
    'typed diplomatic events preserve closed schemas and explicit nulls',
    () {
      for (final source in [
        _message,
        _relation,
        _proposal('diplomaticProposalExpired', {}),
      ]) {
        for (final key in source.keys) {
          final missing = {...source}..remove(key);
          expect(
            () => AonwClientEvent.fromJson(missing),
            throwsFormatException,
            reason: key,
          );
        }
        expect(
          () => AonwClientEvent.fromJson({
            ...source,
            'privateHistory': <Object?>[],
          }),
          throwsFormatException,
        );
      }
      expect(
        (AonwClientEvent.fromJson({..._message, 'promiseDueTurn': null})
                as AonwDiplomaticMessageRespondedEvent)
            .promiseDueTurn,
        isNull,
      );
      expect(
        () => AonwClientEvent.fromJson({..._relation, 'newStatus': 'ally'}),
        throwsFormatException,
      );
    },
  );
}

Map<String, Object?> _proposal(String type, Map<String, Object?> extra) => {
  'type': type,
  'proposalId': 'proposal',
  'fromPlayerId': 'a',
  'toPlayerId': 'b',
  'kind': 'truce',
  ...extra,
};
const _message = <String, Object?>{
  'type': 'diplomaticMessageResponded',
  'messageId': 'message',
  'fromPlayerId': 'a',
  'toPlayerId': 'b',
  'topic': 'avoidEscalation',
  'response': 'conciliatory',
  'relationDelta': -4,
  'relationScoreAfter': 37,
  'promiseDueTurn': 8,
};
const _relation = <String, Object?>{
  'type': 'diplomaticRelationChanged',
  'playerAId': 'a',
  'playerBId': 'b',
  'oldStatus': 'neutral',
  'newStatus': 'truce',
  'reason': 'proposalAccepted',
  'expiresOnTurn': 12,
};
