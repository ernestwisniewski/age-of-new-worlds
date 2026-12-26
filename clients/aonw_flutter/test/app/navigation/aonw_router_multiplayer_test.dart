import 'package:aonw_flutter/app/navigation/aonw_app.dart';
import 'package:aonw_flutter/app/navigation/aonw_router.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/network_game_session_port.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/multiplayer/application/multiplayer_access_port.dart';
import 'package:aonw_flutter/features/multiplayer/application/multiplayer_coordinator.dart';
import 'package:aonw_flutter/features/multiplayer/application/multiplayer_session_port.dart';
import 'package:aonw_flutter/features/multiplayer/presentation/multiplayer_access_controller.dart';
import 'package:aonw_flutter/features/multiplayer/presentation/multiplayer_controller.dart';
import 'package:aonw_flutter/features/multiplayer/read_model/multiplayer_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/map_test_fixture.dart';

void main() {
  testWidgets('checks multiplayer access before enabling the main menu', (
    tester,
  ) async {
    final mapController = MapPresentationController(
      capabilities: testGameSessionCapabilities(
        FakeGameSession.success(testMapScene()),
      ),
    );
    final multiplayerController = MultiplayerController(
      MultiplayerCoordinator(
        session: _MultiplayerSession(),
        documents: const _MultiplayerDocuments(),
      ),
    );
    final accessController = MultiplayerAccessController(
      access: const _UpdateRequiredAccess(),
    );

    await tester.pumpWidget(
      AonwApp(
        mapController: mapController,
        multiplayerAccessController: accessController,
        multiplayerController: multiplayerController,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('A newer version is ready'), findsAtLeast(1));
    final multiplayer = tester.widget<InkWell>(
      find.descendant(
        of: find.byKey(const ValueKey('multiplayer')),
        matching: find.byType(InkWell),
      ),
    );
    expect(multiplayer.onTap, isNull);

    final singlePlayer = tester.widget<InkWell>(
      find.descendant(
        of: find.byKey(const ValueKey('single-player')),
        matching: find.byType(InkWell),
      ),
    );
    expect(singlePlayer.onTap, isNotNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('offers sign-in after multiplayer access becomes current', (
    tester,
  ) async {
    final mapController = MapPresentationController(
      capabilities: testGameSessionCapabilities(
        FakeGameSession.success(testMapScene()),
      ),
    );
    final multiplayerController = MultiplayerController(
      MultiplayerCoordinator(
        session: _MultiplayerSession(restoredAccount: null),
        documents: const _MultiplayerDocuments(),
      ),
    );
    final accessController = MultiplayerAccessController(
      access: const _CurrentAccess(),
    );

    await tester.pumpWidget(
      AonwApp(
        mapController: mapController,
        multiplayerAccessController: accessController,
        multiplayerController: multiplayerController,
        initialRoute: AonwRoute.loadGame,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('online-saves-signed-out')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('open-online-sign-in')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('multiplayer-email')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('opens an online match on the shared map route', (tester) async {
    final scene = testMapScene();
    final gameplay = FakeGameSession.success(scene);
    final network = _NetworkGameSession(scene);
    final multiplayerSession = _MultiplayerSession();
    final mapController = MapPresentationController(
      capabilities: testGameSessionCapabilities(
        gameplay,
      ).withNetworkGame(network),
    );
    final multiplayerController = MultiplayerController(
      MultiplayerCoordinator(
        session: multiplayerSession,
        documents: const _MultiplayerDocuments(),
      ),
    );
    await multiplayerController.initialize();
    await multiplayerController.createMatch();
    await multiplayerController.setReady(true);
    await multiplayerController.startMatch();

    await tester.pumpWidget(
      AonwApp(
        mapController: mapController,
        multiplayerController: multiplayerController,
        initialRoute: AonwRoute.multiplayer,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('multiplayer-open-game')));
    await tester.pumpAndSettle();

    _expectLobbySetup(network.setups.single);
    expect(find.byKey(const ValueKey('map-viewport')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('open-settings')));
    await tester.pumpAndSettle();
    final options = find.byKey(const ValueKey('map-options-panel'));
    expect(options, findsOneWidget);
    expect(find.byKey(const ValueKey('save-game')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('map-layers')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('map-view-mode-toggle')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('close-map-options')));
    await tester.pumpAndSettle();
    expect(options, findsNothing);

    await tester.tap(find.byKey(const ValueKey('open-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('map-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('map-save-exit')), findsNothing);
    expect(find.byKey(const ValueKey('map-exit')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('map-exit-cancel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('map-viewport')), findsOneWidget);
    expect(network.setups, hasLength(1));

    Navigator.of(
      tester.element(find.byKey(const ValueKey('map-viewport'))),
    ).pop();
    await tester.pumpAndSettle();
    expect(multiplayerSession.reconnectCalls, 1);
    expect(multiplayerSession.resyncCalls, 2);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('resumes a listed online match from Load Game after resync', (
    tester,
  ) async {
    final scene = testMapScene();
    final network = _NetworkGameSession(scene);
    final multiplayerSession = _MultiplayerSession(
      matches: [
        _routerLobby(ready: true, running: true).match,
        _inactiveMatch('finished-match', MultiplayerMatchPhase.finished),
        _inactiveMatch('abandoned-match', MultiplayerMatchPhase.abandoned),
      ],
    );
    final mapController = MapPresentationController(
      capabilities: testGameSessionCapabilities(
        FakeGameSession.success(scene),
      ).withNetworkGame(network),
    );
    final multiplayerController = MultiplayerController(
      MultiplayerCoordinator(
        session: multiplayerSession,
        documents: const _MultiplayerDocuments(),
      ),
    );

    await tester.pumpWidget(
      AonwApp(
        mapController: mapController,
        multiplayerController: multiplayerController,
        initialRoute: AonwRoute.loadGame,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Multiplayer · Verdantia'), findsOneWidget);
    expect(find.text('Match: finished-match'), findsNothing);
    expect(find.text('Match: abandoned-match'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('continue-online-match-1')));
    await tester.pumpAndSettle();

    expect(multiplayerSession.resyncCalls, 1);
    _expectLobbySetup(network.setups.single);
    expect(find.byKey(const ValueKey('map-viewport')), findsOneWidget);

    Navigator.of(
      tester.element(find.byKey(const ValueKey('map-viewport'))),
    ).pop();
    await tester.pumpAndSettle();
    expect(multiplayerSession.reconnectCalls, 1);
    expect(multiplayerSession.resyncCalls, 2);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

void _expectLobbySetup(NetworkMatchSetupView setup) {
  expect(setup.matchId, 'match-1');
  expect(setup.playerId, 'player-1');
  expect(setup.mapId, 'verdantia');
  expect(setup.mapHash, 'map-hash');
  expect(setup.rulesetId, 'aonw-standard');
  expect(setup.rulesetHash, 'ruleset-hash');
}

final class _UpdateRequiredAccess implements MultiplayerAccessPort {
  const _UpdateRequiredAccess();

  @override
  Future<MultiplayerAccessStatus> check() async =>
      MultiplayerAccessStatus.updateRequired;
}

final class _CurrentAccess implements MultiplayerAccessPort {
  const _CurrentAccess();

  @override
  Future<MultiplayerAccessStatus> check() async =>
      MultiplayerAccessStatus.current;
}

final class _NetworkGameSession implements NetworkGameSessionPort {
  _NetworkGameSession(this.scene);

  final MapScene scene;
  final setups = <NetworkMatchSetupView>[];

  @override
  NetworkGameConnectionView get connection =>
      const NetworkGameConnectionView(NetworkGameConnectionPhase.ready);

  @override
  Stream<NetworkGameConnectionView> get connectionChanges =>
      const Stream.empty();

  @override
  Future<MapScene> startNetworkMatch(NetworkMatchSetupView setup) async {
    setups.add(setup);
    return scene;
  }

  @override
  Future<MapScene> reconnectNetworkMatch() async => scene;
}

final class _MultiplayerSession implements MultiplayerSessionPort {
  _MultiplayerSession({
    this.matches = const [],
    this.restoredAccount = const MultiplayerAccountView(userId: 'account-1'),
  });

  final List<MultiplayerMatchView> matches;
  final MultiplayerAccountView? restoredAccount;
  var reconnectCalls = 0;
  var resyncCalls = 0;
  var lobbyView = _routerLobby();

  @override
  Future<MultiplayerAccountView?> restoreAccount() async => restoredAccount;

  @override
  Future<List<MultiplayerMatchView>> listMatches() async => matches;

  @override
  Future<MultiplayerMatchLobbyView> createMatch(
    MultiplayerMatchDocuments documents,
  ) async => lobbyView;

  @override
  Future<void> close() async {}

  @override
  Future<void> reconnect() async => reconnectCalls += 1;

  @override
  Future<MultiplayerAccountView> createAccount({
    required String email,
    required String password,
    required String displayName,
  }) => throw UnsupportedError('Not used by this test.');

  @override
  Future<MultiplayerMatchLobbyView> joinMatch({
    required String matchId,
    required String playerId,
  }) => throw UnsupportedError('Not used by this test.');

  @override
  Future<MultiplayerMatchLobbyView> lobby(String matchId) async => lobbyView;

  @override
  Future<MultiplayerMatchLobbyView> setReady({
    required String matchId,
    required bool ready,
  }) async {
    lobbyView = _routerLobby(ready: ready);
    return lobbyView;
  }

  @override
  Future<MultiplayerMatchLobbyView> startMatch(String matchId) async {
    lobbyView = _routerLobby(ready: true, running: true);
    return lobbyView;
  }

  @override
  Future<MultiplayerMatchView> leaveLobby(String matchId) async =>
      lobbyView.match;

  @override
  Future<MultiplayerProjectionView> resync(String matchId) async {
    resyncCalls += 1;
    return _projection;
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<MultiplayerAccountView> signIn({
    required String email,
    required String password,
  }) => throw UnsupportedError('Not used by this test.');

  @override
  Future<MultiplayerCommandView> submitTurn({
    required String matchId,
    required String clientCommandId,
    required int expectedRevision,
  }) => throw UnsupportedError('Not used by this test.');

  @override
  Future<MultiplayerCommandView> kickParticipant({
    required String matchId,
    required String clientCommandId,
    required int expectedRevision,
    required String targetPlayerId,
  }) => throw UnsupportedError('Not used by this test.');

  @override
  Future<MultiplayerCommandView> resignMatch({
    required String matchId,
    required String clientCommandId,
    required int expectedRevision,
  }) => throw UnsupportedError('Not used by this test.');
}

final class _MultiplayerDocuments implements MultiplayerMatchDocumentSource {
  const _MultiplayerDocuments();

  @override
  Future<MultiplayerMatchDocuments> load(
    MultiplayerMatchSetupView setup,
  ) async => const MultiplayerMatchDocuments(
    mapId: 'verdantia',
    mapDocument: '{}',
    scenarioDocument: '{}',
    rulesetId: 'aonw-standard',
    matchIdentityDocument: '{}',
    fogEnabled: true,
    creatorPlayerId: 'player-1',
  );
}

const _projection = MultiplayerProjectionView(
  matchId: 'match-1',
  playerId: 'player-1',
  revision: 7,
  stateDigest: 'digest-7',
  eventOffset: 10,
  turn: 1,
  ownTurnState: MultiplayerTurnStateView.active,
  ownSubmitted: false,
  requiredSubmissionCount: 2,
  submittedCount: 0,
  visibleUnitCount: 1,
  outcomeCondition: 'ongoing',
  winnerPlayerId: null,
);

MultiplayerMatchLobbyView _routerLobby({
  bool ready = false,
  bool running = false,
}) => MultiplayerMatchLobbyView(
  match: MultiplayerMatchView(
    matchId: 'match-1',
    mapId: 'verdantia',
    mapHash: 'map-hash',
    rulesetId: 'aonw-standard',
    rulesetHash: 'ruleset-hash',
    phase: running
        ? MultiplayerMatchPhase.running
        : MultiplayerMatchPhase.lobby,
    hostPlayerId: 'player-1',
    startedAt: running ? DateTime.utc(2026) : null,
    revision: 7,
    eventOffset: 10,
  ),
  participants: [
    MultiplayerLobbyParticipantView(
      country: 'poland',
      colorValue: 0xff8b2424,
      playerId: 'player-1',
      name: 'Player one',
      kind: 'human',
      isHost: true,
      isClaimed: true,
      isConnected: true,
      isReady: ready,
      isCurrentUser: true,
    ),
    const MultiplayerLobbyParticipantView(
      country: 'germany',
      colorValue: 0xff24608b,
      playerId: 'player-2',
      name: 'Computer',
      kind: 'ai',
      isHost: false,
      isClaimed: false,
      isConnected: false,
      isReady: true,
      isCurrentUser: false,
    ),
  ],
  canStart: !running && ready,
);

MultiplayerMatchView _inactiveMatch(
  String matchId,
  MultiplayerMatchPhase phase,
) => MultiplayerMatchView(
  matchId: matchId,
  mapId: 'map-1',
  mapHash: 'map-hash',
  rulesetId: 'ruleset-1',
  rulesetHash: 'ruleset-hash',
  phase: phase,
  hostPlayerId: 'player-1',
  startedAt: DateTime.utc(2026),
  revision: 7,
  eventOffset: 10,
);
