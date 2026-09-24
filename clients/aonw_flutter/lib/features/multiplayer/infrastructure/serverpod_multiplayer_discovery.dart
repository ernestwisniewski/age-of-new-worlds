part of 'serverpod_multiplayer_session.dart';

server.GameCreateMatchRequest _creationRequest(
  MultiplayerMatchDocuments documents,
) => server.GameCreateMatchRequest(
  mapId: documents.mapId,
  mapDocument: documents.mapDocument,
  scenarioDocument: documents.scenarioDocument,
  rulesetId: documents.rulesetId,
  matchIdentityJson: documents.matchIdentityDocument,
  fogEnabled: documents.fogEnabled,
  creatorPlayerId: documents.creatorPlayerId,
  visibility: documents.visibility.name,
  name: documents.name,
);

Future<PublicLobbyPageView> _readPublicLobbies(
  ServerpodMultiplayerSession session,
  int? cursor,
) async {
  session._ensureAuthenticated();
  try {
    return decodePublicLobbyPage(
      await session._client.game.publicLobbies(beforeListingId: cursor),
    );
  } on Object catch (error, stackTrace) {
    throw _translate(error, stackTrace);
  }
}
