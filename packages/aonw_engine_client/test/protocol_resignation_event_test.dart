import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('preserves the authoritative resignation identity and turn', () {
    final event =
        AonwClientEvent.fromJson({
              'type': 'playerResigned',
              'turn': 7,
              'playerId': 'player-2',
            })
            as AonwPlayerResignedEvent;
    expect(event.kind, AonwClientEventKind.playerResigned);
    expect(event.turn, 7);
    expect(event.playerId, 'player-2');
  });

  test('rejects malformed resignation events', () {
    for (final patch in <Map<String, Object?>>[
      {'turn': -1},
      {'turn': '7'},
      {'playerId': ''},
      {'playerId': null},
      {'reason': 'not part of a resignation'},
    ]) {
      expect(
        () => AonwClientEvent.fromJson({
          'type': 'playerResigned',
          'turn': 7,
          'playerId': 'player-2',
          ...patch,
        }),
        throwsFormatException,
      );
    }
  });
}
