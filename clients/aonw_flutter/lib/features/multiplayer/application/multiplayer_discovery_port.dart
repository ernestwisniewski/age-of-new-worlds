import '../read_model/multiplayer_discovery_view.dart';
import '../read_model/multiplayer_view.dart';

abstract interface class MultiplayerDiscoveryPort {
  Future<PublicLobbyPageView> publicLobbies({int? beforeListingId});
  Future<MultiplayerMatchLobbyView> joinInvitation(String inviteCode);
  Future<MultiplayerMatchLobbyView> quickplay(
    MultiplayerMatchDocuments fallback,
  );
}
