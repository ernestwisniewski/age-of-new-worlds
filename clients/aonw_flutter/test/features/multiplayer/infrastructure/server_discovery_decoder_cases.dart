part of 'server_lobby_decoder_test.dart';

void serverDiscoveryDecoderCases() {
  test('directory preserves names, seat identity and exclusive cursor', () {
    final page = decodePublicLobbyPage(_publicPage());
    expect(page.beforeListingId, 10);
    expect(page.matches.single.name, 'Open game');
    expect(page.matches.single.availableSeats.single.playerId, 'player-2');
    expect(page.matches.single.availableSeats.single.country, 'germany');
    expect(() => page.matches.clear(), throwsUnsupportedError);
  });
  test(
    'directory rejects duplicate, closed and inconsistent public entries',
    () {
      final duplicate = _publicPage();
      duplicate.matches.add(duplicate.matches.single);
      expect(() => decodePublicLobbyPage(duplicate), throwsFormatException);
      final closed = _publicPage();
      closed.matches.single.match.state = 'finished';
      closed.matches.single.match.startedAt = DateTime.utc(2026);
      expect(() => decodePublicLobbyPage(closed), throwsFormatException);
      final counts = _publicPage();
      counts.matches.single.totalSeats = 99;
      expect(() => decodePublicLobbyPage(counts), throwsFormatException);
      final empty = _publicPage();
      empty.matches.single.availableSeats.clear();
      expect(() => decodePublicLobbyPage(empty), throwsFormatException);
    },
  );
  test(
    'directory rejects invalid page and seat identity before presentation',
    () {
      final page = _publicPage()..beforeListingId = 0;
      expect(() => decodePublicLobbyPage(page), throwsFormatException);
      final country = _publicPage();
      country.matches.single.availableSeats.single.country = 'unknown';
      expect(() => decodePublicLobbyPage(country), throwsFormatException);
      final color = _publicPage();
      color.matches.single.availableSeats.single.colorValue = -1;
      expect(() => decodePublicLobbyPage(color), throwsFormatException);
      final duplicate = _publicPage();
      duplicate.matches.single.availableSeats.add(
        duplicate.matches.single.availableSeats.single,
      );
      duplicate.matches.single.totalSeats++;
      expect(() => decodePublicLobbyPage(duplicate), throwsFormatException);
    },
  );
  test('invitation metadata is accepted only for a private waiting room', () {
    final value = _lobby()
      ..inviteCode = 'invite-code'
      ..name = 'Friends';
    expect(decodeServerLobby(value).inviteCode, 'invite-code');
    for (final visibility in ['public', 'quickplay', 'unknown']) {
      value.visibility = visibility;
      expect(() => decodeServerLobby(value), throwsFormatException);
    }
    value.visibility = 'private';
    value.match.state = 'running';
    value.match.startedAt = DateTime.utc(2026);
    expect(() => decodeServerLobby(value), throwsFormatException);
  });
}

server.GamePublicLobbyPage _publicPage() => server.GamePublicLobbyPage(
  beforeListingId: 10,
  matches: [
    server.GamePublicLobbyView(
      match: _lobby().match,
      name: 'Open game',
      occupiedSeats: 1,
      totalSeats: 2,
      availableSeats: [
        server.GameLobbySeatView(
          playerId: 'player-2',
          name: 'Player two',
          country: 'germany',
          colorValue: 0xff24608b,
        ),
      ],
    ),
  ],
);
