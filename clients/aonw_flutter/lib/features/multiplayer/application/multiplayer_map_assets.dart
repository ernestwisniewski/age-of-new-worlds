import '../../local_game/application/local_game_catalog.dart';
import '../../map/application/map_session_port.dart';
import '../../map/application/network_game_session_port.dart';
import '../read_model/multiplayer_view.dart';

NetworkMatchSetupView networkMatchForLobby(MultiplayerMatchLobbyView lobby) =>
    NetworkMatchSetupView(
      matchId: lobby.match.matchId,
      playerId: lobby.currentParticipant.playerId,
      mapId: lobby.match.mapId,
      mapHash: lobby.match.mapHash,
      rulesetId: lobby.match.rulesetId,
      rulesetHash: lobby.match.rulesetHash,
    );

/// Only packaged catalog entries may provide asset paths for remote matches.
MapAssetPaths? multiplayerMapAssets({
  required String mapId,
  required String rulesetId,
  required String playerId,
}) {
  for (final entry in LocalGameCatalog.entries) {
    if (entry.mapId != mapId || entry.rulesetId != rulesetId) continue;
    if (!entry.participantIds.contains(playerId)) return null;
    return MapAssetPaths(
      document: entry.assets.document,
      bundleManifest: entry.assets.bundleManifest,
      scenarioDocument: entry.assets.scenarioDocument,
      actorPlayerId: playerId,
    );
  }
  return null;
}
