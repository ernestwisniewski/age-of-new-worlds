import 'multiplayer_view.dart';

final class PublicLobbySeatView {
  const PublicLobbySeatView({
    required this.playerId,
    required this.name,
    required this.country,
    required this.colorValue,
  });
  final String playerId;
  final String name;
  final String country;
  final int colorValue;
}

final class PublicLobbyView {
  const PublicLobbyView({
    required this.match,
    required this.name,
    required this.availableSeats,
    required this.occupiedSeats,
    required this.totalSeats,
  });
  final MultiplayerMatchView match;
  final String name;
  final List<PublicLobbySeatView> availableSeats;
  final int occupiedSeats;
  final int totalSeats;
}

final class PublicLobbyPageView {
  const PublicLobbyPageView({required this.matches, this.beforeListingId});
  final List<PublicLobbyView> matches;
  final int? beforeListingId;
}
