import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_server_client/aonw_server_client.dart' as server;

import '../read_model/multiplayer_discovery_view.dart';
import '../read_model/multiplayer_view.dart';
import 'server_lobby_decoder.dart';

PublicLobbyPageView decodePublicLobbyPage(server.GamePublicLobbyPage value) {
  if (value.matches.length > 32 ||
      (value.beforeListingId != null && value.beforeListingId! <= 0)) {
    throw const FormatException('Invalid public lobby page.');
  }
  final seen = <String>{};
  return PublicLobbyPageView(
    matches: List.unmodifiable([
      for (final lobby in value.matches) _decodePublicLobby(lobby, seen),
    ]),
    beforeListingId: value.beforeListingId,
  );
}

PublicLobbyView _decodePublicLobby(
  server.GamePublicLobbyView lobby,
  Set<String> seen,
) {
  final match = decodeServerMatch(lobby.match);
  if (!seen.add(match.matchId) ||
      match.phase != MultiplayerMatchPhase.lobby ||
      lobby.name.runes.length > 80 ||
      lobby.availableSeats.isEmpty ||
      lobby.occupiedSeats < 1 ||
      lobby.totalSeats != lobby.occupiedSeats + lobby.availableSeats.length) {
    throw const FormatException('Invalid public lobby.');
  }
  final seats = <String>{};
  return PublicLobbyView(
    match: match,
    name: lobby.name,
    occupiedSeats: lobby.occupiedSeats,
    totalSeats: lobby.totalSeats,
    availableSeats: List.unmodifiable([
      for (final seat in lobby.availableSeats) _decodeSeat(seat, seats),
    ]),
  );
}

PublicLobbySeatView _decodeSeat(
  server.GameLobbySeatView value,
  Set<String> seen,
) {
  if (value.playerId.isEmpty ||
      value.name.isEmpty ||
      !seen.add(value.playerId) ||
      !AonwPlayerCountry.values.any(
        (country) => country.name == value.country,
      ) ||
      value.colorValue < 0 ||
      value.colorValue > 0xffffffff) {
    throw const FormatException('Invalid public lobby seat.');
  }
  return PublicLobbySeatView(
    playerId: value.playerId,
    name: value.name,
    country: value.country,
    colorValue: value.colorValue,
  );
}
