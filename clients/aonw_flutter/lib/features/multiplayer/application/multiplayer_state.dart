import '../read_model/multiplayer_discovery_view.dart';
import '../read_model/multiplayer_view.dart';

sealed class MultiplayerState {
  const MultiplayerState();
}

final class MultiplayerStarting extends MultiplayerState {
  const MultiplayerStarting();
}

final class MultiplayerSignedOut extends MultiplayerState {
  const MultiplayerSignedOut({this.failureCode});

  final String? failureCode;
}

final class MultiplayerAuthenticating extends MultiplayerState {
  const MultiplayerAuthenticating();
}

final class MultiplayerLobby extends MultiplayerState {
  const MultiplayerLobby({
    required this.account,
    required this.matches,
    this.busy = false,
    this.failureCode,
    this.directory,
  });

  final MultiplayerAccountView account;
  final List<MultiplayerMatchView> matches;
  final bool busy;
  final String? failureCode;
  final PublicLobbyPageView? directory;

  MultiplayerLobby copyWith({
    List<MultiplayerMatchView>? matches,
    PublicLobbyPageView? directory,
    bool? busy,
    String? failureCode,
    bool clearFailure = false,
  }) => MultiplayerLobby(
    account: account,
    matches: matches ?? this.matches,
    directory: directory ?? this.directory,
    busy: busy ?? this.busy,
    failureCode: clearFailure ? null : failureCode ?? this.failureCode,
  );
}

final class MultiplayerInMatch extends MultiplayerState {
  const MultiplayerInMatch({
    required this.account,
    required this.phase,
    required this.projection,
    required this.lobby,
    this.commandPending = false,
    this.failureCode,
  });

  final MultiplayerAccountView account;
  final NetworkSessionPhase phase;
  final MultiplayerProjectionView projection;
  final MultiplayerMatchLobbyView lobby;
  final bool commandPending;
  final String? failureCode;

  MultiplayerInMatch copyWith({
    NetworkSessionPhase? phase,
    MultiplayerProjectionView? projection,
    MultiplayerMatchLobbyView? lobby,
    bool? commandPending,
    String? failureCode,
    bool clearFailure = false,
  }) => MultiplayerInMatch(
    account: account,
    phase: phase ?? this.phase,
    projection: projection ?? this.projection,
    lobby: lobby ?? this.lobby,
    commandPending: commandPending ?? this.commandPending,
    failureCode: clearFailure ? null : failureCode ?? this.failureCode,
  );
}

enum LobbyConnectionPhase { connecting, connected, reconnecting, offline }

final class MultiplayerWaitingRoom extends MultiplayerState {
  const MultiplayerWaitingRoom({
    required this.account,
    required this.lobby,
    this.busy = false,
    this.connection = LobbyConnectionPhase.connected,
    this.failureCode,
  });

  final MultiplayerAccountView account;
  final MultiplayerMatchLobbyView lobby;
  final bool busy;
  final LobbyConnectionPhase connection;
  final String? failureCode;

  MultiplayerWaitingRoom copyWith({
    MultiplayerMatchLobbyView? lobby,
    bool? busy,
    LobbyConnectionPhase? connection,
    String? failureCode,
    bool clearFailure = false,
  }) => MultiplayerWaitingRoom(
    account: account,
    lobby: lobby ?? this.lobby,
    busy: busy ?? this.busy,
    connection: connection ?? this.connection,
    failureCode: clearFailure ? null : failureCode ?? this.failureCode,
  );
}
