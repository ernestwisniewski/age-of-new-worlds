part of 'multiplayer_screen.dart';

final class _PublicLobbyDirectory extends StatelessWidget {
  const _PublicLobbyDirectory({required this.controller, required this.state});
  final MultiplayerController controller;
  final MultiplayerLobby state;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.aonwL10n.lobbyCopy('publicTitle'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      OutlinedButton.icon(
        key: const ValueKey('multiplayer-refresh-public'),
        onPressed: state.busy ? null : controller.loadPublicLobbies,
        icon: const Icon(Icons.refresh),
        label: Text(context.aonwL10n.refreshMatches),
      ),
      if (state.directory?.matches.isEmpty ?? !state.busy)
        Text(context.aonwL10n.lobbyCopy('publicEmpty')),
      for (final lobby in state.directory?.matches ?? <PublicLobbyView>[])
        _PublicLobbyCard(
          lobby: lobby,
          controller: controller,
          busy: state.busy,
        ),
      if (state.directory?.beforeListingId != null)
        OutlinedButton(
          key: const ValueKey('multiplayer-more-public'),
          onPressed: state.busy
              ? null
              : () => controller.loadPublicLobbies(nextPage: true),
          child: Text(context.aonwL10n.lobbyCopy('more')),
        ),
    ],
  );
}

final class _PublicLobbyCard extends StatelessWidget {
  const _PublicLobbyCard({
    required this.lobby,
    required this.controller,
    required this.busy,
  });
  final PublicLobbyView lobby;
  final MultiplayerController controller;
  final bool busy;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AonwSpacing.sm),
    child: AonwPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            lobby.name.isEmpty
                ? context.aonwL10n.lobbyCopy('unnamed')
                : lobby.name,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(lobby.match.mapId),
          Text(
            context.aonwL10n.lobbySeatCount(
              lobby.occupiedSeats,
              lobby.totalSeats,
            ),
          ),
          for (final seat in lobby.availableSeats)
            OutlinedButton.icon(
              key: ValueKey((
                'multiplayer-public-seat',
                lobby.match.matchId,
                seat.playerId,
              )),
              onPressed: busy
                  ? null
                  : () => controller.joinMatch(
                      matchId: lobby.match.matchId,
                      playerId: seat.playerId,
                    ),
              icon: Icon(Icons.flag, color: Color(seat.colorValue)),
              label: Text(
                '${context.aonwL10n.joinMultiplayerMatch} · ${context.aonwL10n.countryName(seat.country)}',
              ),
            ),
        ],
      ),
    ),
  );
}
