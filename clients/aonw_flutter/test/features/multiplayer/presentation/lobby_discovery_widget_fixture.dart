part of 'multiplayer_screen_test.dart';

final class _DiscoverySession extends _Session
    implements MultiplayerDiscoveryPort {
  String? invitationUsed;
  String? seatUsed;
  var publicReads = 0;
  var quickplayCalls = 0;
  @override
  Future<PublicLobbyPageView> publicLobbies({int? beforeListingId}) async {
    publicReads++;
    return PublicLobbyPageView(
      matches: [
        PublicLobbyView(
          match: _matchLobby().match,
          name: 'Northern alliance',
          occupiedSeats: 1,
          totalSeats: 2,
          availableSeats: const [
            PublicLobbySeatView(
              playerId: 'player-2',
              name: 'Player two',
              country: 'germany',
              colorValue: 0xff24608b,
            ),
          ],
        ),
      ],
    );
  }

  @override
  Future<MultiplayerMatchLobbyView> createMatch(
    MultiplayerMatchDocuments documents,
  ) async => _lobby = _matchLobby(
    name: documents.name,
    visibility: documents.visibility,
    inviteCode: documents.visibility == MultiplayerLobbyVisibility.private
        ? '9c10e31f-2915-4d47-95d7-64b3e400cf5e'
        : null,
  );
  @override
  Future<MultiplayerMatchLobbyView> joinMatch({
    required String matchId,
    required String playerId,
  }) async {
    seatUsed = playerId;
    return _lobby = _matchLobby(
      visibility: MultiplayerLobbyVisibility.public,
      currentPlayerId: playerId,
    );
  }

  @override
  Future<MultiplayerMatchLobbyView> joinInvitation(String code) async {
    invitationUsed = code;
    return _lobby = _matchLobby(inviteCode: code, currentPlayerId: 'player-2');
  }

  @override
  Future<MultiplayerMatchLobbyView> quickplay(
    MultiplayerMatchDocuments fallback,
  ) async {
    quickplayCalls++;
    return _lobby = _matchLobby(
      visibility: MultiplayerLobbyVisibility.quickplay,
      ready: true,
      guestClaimed: false,
    );
  }
}

Future<void> _selectLobbyEntry(WidgetTester tester, String mode) async {
  final selector = find.byKey(const ValueKey('multiplayer-entry-mode'));
  await tester.ensureVisible(selector);
  await tester.pumpAndSettle();
  final l10n = tester.element(selector).aonwL10n;
  await tester.tap(selector);
  await tester.pumpAndSettle();
  final entry = find.text(l10n.lobbyFlow(mode)).last;
  await tester.ensureVisible(entry);
  await tester.pumpAndSettle();
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

Future<void> _reachLobbyAction(WidgetTester tester, String key) async {
  final action = find.byKey(ValueKey(key));
  await tester.ensureVisible(action);
  await tester.pumpAndSettle();
  expect(action.hitTestable(), findsOneWidget, reason: key);
}
