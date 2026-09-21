import 'dart:convert';
import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('local continuation is a typed read operation', () {
    expect(
      jsonDecode(
        AonwClientRequest.nextLocalParticipant(afterPlayerId: 'human').toJson(),
      ),
      {
        'apiVersion': aonwClientApiVersion,
        'request': {'type': 'nextLocalParticipant', 'afterPlayerId': 'human'},
      },
    );
    for (final player in ['ai', null]) {
      final body = <String, Object?>{
        'type': 'nextLocalParticipant',
        'stamp': {
          'revision': 3,
          'stateDigest': 'digest',
          'mapHash': 'map',
          'rulesetHash': 'rules',
        },
        'playerId': player,
      };
      AonwNextLocalParticipantResponse parse() => AonwClientResponse.parse(
        jsonEncode({
          'apiVersion': aonwClientApiVersion,
          'outcome': {'status': 'success', 'response': body},
        }),
      ).require<AonwNextLocalParticipantResponse>();
      expect(parse().playerId, player);
      body.remove('playerId');
      expect(parse, throwsFormatException);
    }
  });
}
