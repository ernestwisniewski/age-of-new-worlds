import 'dart:async';
import 'dart:ui' as ui;

import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_menu_backdrop.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/multiplayer/application/account_profile_port.dart';
import 'package:aonw_flutter/features/multiplayer/application/multiplayer_coordinator.dart';
import 'package:aonw_flutter/features/multiplayer/application/multiplayer_discovery_port.dart';
import 'package:aonw_flutter/features/multiplayer/application/multiplayer_session_port.dart';
import 'package:aonw_flutter/features/multiplayer/presentation/multiplayer_controller.dart';
import 'package:aonw_flutter/features/multiplayer/presentation/multiplayer_screen.dart';
import 'package:aonw_flutter/features/multiplayer/read_model/multiplayer_discovery_view.dart';
import 'package:aonw_flutter/features/multiplayer/read_model/multiplayer_view.dart';
import 'package:aonw_flutter/features/settings/presentation/account_profile_settings.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

part 'account_profile_widget_cases.dart';
part 'lobby_layout_cases.dart';
part 'lobby_golden_cases.dart';
part 'lobby_presence_widget_cases.dart';
part 'lobby_discovery_widget_cases.dart';
part 'lobby_discovery_golden_cases.dart';
part 'lobby_discovery_widget_fixture.dart';

void main() {
  accountProfileWidgetCases();
  lobbyLayoutCases();
  onlineSetupLayoutCases();
  lobbyGoldenCases();
  lobbyPresenceWidgetCases();
  lobbyDiscoveryWidgetCases();
  lobbyDiscoveryGoldenCases();
  testWidgets('configures a match and exposes an accessible turn action', (
    tester,
  ) async {
    MultiplayerProjectionView? openedProjection;
    final session = _Session();
    final documents = _Documents();
    final coordinator = MultiplayerCoordinator(
      session: session,
      documents: documents,
    );
    final controller = MultiplayerController(coordinator);
    addTearDown(controller.dispose);
    await controller.initialize();

    await tester.pumpWidget(
      LocalizedTestApp(
        home: MultiplayerScreen(
          controller: controller,
          onOpenGame: (projection) async => openedProjection = projection,
        ),
      ),
    );
    expect(find.text('Simultaneous'), findsOneWidget);
    expect(find.text('Victory paths'), findsOneWidget);
    expect(find.text('From settlement to empire'), findsOneWidget);
    expect(find.byKey(const ValueKey('multiplayer-turn-mode')), findsOneWidget);

    final scenario = find.byKey(
      const ValueKey((
        'multiplayer-scenario',
        LocalGameScenarioView.starterDuel,
      )),
    );
    await tester.ensureVisible(scenario);
    await tester.pumpAndSettle();
    await tester.tap(scenario);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dravonia').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('multiplayer-fog-of-war')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('multiplayer-fog-of-war')));
    await tester.pumpAndSettle();

    final createMatch = find.byKey(const ValueKey('multiplayer-create-match'));
    await tester.scrollUntilVisible(
      createMatch,
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(createMatch);
    await tester.pumpAndSettle();

    expect(documents.lastSetup?.mapId, 'dravonia');
    expect(documents.lastSetup?.creatorCountry, 'poland');
    expect(documents.lastSetup?.fogEnabled, isFalse);
    expect(find.textContaining('Poland · Human'), findsOneWidget);
    expect(find.textContaining('Germany · Human'), findsOneWidget);
    final avatars = tester.widgetList<CircleAvatar>(find.byType(CircleAvatar));
    expect(
      avatars.map((avatar) => avatar.backgroundColor),
      containsAll([const Color(0xff8b2424), const Color(0xff24608b)]),
    );

    expect(
      find.byKey(const ValueKey('multiplayer-start-match')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('multiplayer-ready')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('multiplayer-start-match')));
    await tester.pumpAndSettle();

    final submit = find.byKey(const ValueKey('multiplayer-submit-turn'));
    expect(submit, findsOneWidget);
    final semantics = tester.getSemantics(submit);
    expect(semantics.flagsCollection.isButton, isTrue);
    expect(semantics.flagsCollection.isEnabled, ui.Tristate.isTrue);

    await tester.tap(find.byKey(const ValueKey('multiplayer-open-game')));
    await tester.pump();
    expect(openedProjection, same(_projection));

    await tester.tap(
      find.byKey(const ValueKey(('multiplayer-kick', 'player-2'))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('multiplayer-confirm-kick')), findsOne);
    await tester.tap(find.byKey(const ValueKey('multiplayer-confirm-kick')));
    await tester.pumpAndSettle();

    expect(session.kickCount, 1);
    expect(
      find.byKey(
        const ValueKey(('multiplayer-active-participant', 'player-2')),
      ),
      findsNothing,
    );
  });

  testWidgets('confirms an authoritative resignation before leaving a match', (
    tester,
  ) async {
    final session = _Session();
    final coordinator = MultiplayerCoordinator(
      session: session,
      documents: _Documents(),
    );
    final controller = MultiplayerController(coordinator);
    addTearDown(controller.dispose);
    await controller.initialize();
    await coordinator.createMatch();
    await coordinator.setReady(true);
    await coordinator.startMatch();

    await tester.pumpWidget(
      LocalizedTestApp(home: MultiplayerScreen(controller: controller)),
    );
    await tester.tap(find.byKey(const ValueKey('multiplayer-leave-match')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('multiplayer-confirm-resignation')),
      findsOneWidget,
    );
    expect(session.resignCount, 0);
    await tester.tap(
      find.byKey(const ValueKey('multiplayer-confirm-resignation')),
    );
    await tester.pumpAndSettle();

    expect(session.resignCount, 1);
    expect(
      find.byKey(const ValueKey('multiplayer-create-match')),
      findsOneWidget,
    );
  });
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

const _kickedProjection = MultiplayerProjectionView(
  matchId: 'match-1',
  playerId: 'player-1',
  revision: 8,
  stateDigest: 'digest-8',
  eventOffset: 11,
  turn: 1,
  ownTurnState: MultiplayerTurnStateView.active,
  ownSubmitted: false,
  requiredSubmissionCount: 1,
  submittedCount: 0,
  visibleUnitCount: 1,
  outcomeCondition: 'ongoing',
  winnerPlayerId: null,
);

const _resignedProjection = MultiplayerProjectionView(
  matchId: 'match-1',
  playerId: 'player-1',
  revision: 8,
  stateDigest: 'digest-8-resigned',
  eventOffset: 12,
  turn: 1,
  ownTurnState: MultiplayerTurnStateView.finished,
  ownSubmitted: false,
  requiredSubmissionCount: 1,
  submittedCount: 0,
  visibleUnitCount: 1,
  outcomeCondition: 'resignation',
  winnerPlayerId: 'player-2',
);

final class _Session implements MultiplayerSessionPort, AccountProfilePort {
  var profileName = 'Original';
  Object? profileFailure;
  var profileReads = 0;
  @override
  Future<AccountProfileView> readProfile() async {
    profileReads++;
    return AccountProfileView(userId: 'account-1', displayName: profileName);
  }

  @override
  Future<AccountProfileView> updateDisplayName(String name) async {
    if (profileFailure != null) throw profileFailure!;
    profileName = name.trim();
    return AccountProfileView(userId: 'account-1', displayName: profileName);
  }

  var _lobby = _matchLobby();
  var kickCount = 0;
  var resignCount = 0;

  @override
  Future<MultiplayerAccountView?> restoreAccount() async =>
      const MultiplayerAccountView(userId: 'account-1');

  @override
  Future<List<MultiplayerMatchView>> listMatches() async => const [];

  @override
  Future<MultiplayerMatchLobbyView> createMatch(
    MultiplayerMatchDocuments documents,
  ) async => _lobby;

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
  Future<MultiplayerMatchLobbyView> lobby(String matchId) async => _lobby;

  @override
  Future<MultiplayerMatchLobbyView> setReady({
    required String matchId,
    required bool ready,
  }) async {
    _lobby = _matchLobby(ready: ready);
    return _lobby;
  }

  @override
  Future<MultiplayerMatchLobbyView> startMatch(String matchId) async {
    _lobby = _matchLobby(ready: true, running: true);
    return _lobby;
  }

  @override
  Future<MultiplayerMatchView> leaveLobby(String matchId) async => _lobby.match;

  @override
  Future<void> reconnect() => throw UnsupportedError('Not used by this test.');

  @override
  Future<MultiplayerProjectionView> resync(String matchId) async => _projection;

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
  }) async {
    kickCount += 1;
    _lobby = _matchLobby(
      ready: true,
      running: true,
      guestClaimed: false,
      revision: 8,
      eventOffset: 11,
    );
    return MultiplayerCommandView(
      clientCommandId: clientCommandId,
      initialEventOffset: 10,
      finalEventOffset: 11,
      duplicate: false,
      accepted: true,
      rejectionCode: null,
      projection: _kickedProjection,
    );
  }

  @override
  Future<MultiplayerCommandView> resignMatch({
    required String matchId,
    required String clientCommandId,
    required int expectedRevision,
  }) async {
    resignCount += 1;
    return MultiplayerCommandView(
      clientCommandId: clientCommandId,
      initialEventOffset: 10,
      finalEventOffset: 12,
      duplicate: false,
      accepted: true,
      rejectionCode: null,
      projection: _resignedProjection,
    );
  }

  @override
  Future<void> close() async {}
}

MultiplayerMatchLobbyView _matchLobby({
  bool ready = false,
  bool running = false,
  bool guestClaimed = true,
  int revision = 7,
  int eventOffset = 10,
  String currentPlayerId = 'player-1',
  MultiplayerLobbyVisibility visibility = MultiplayerLobbyVisibility.private,
  String? inviteCode,
  String name = '',
}) => MultiplayerMatchLobbyView(
  visibility: visibility,
  inviteCode: inviteCode,
  name: name,
  match: MultiplayerMatchView(
    matchId: 'match-1',
    mapId: 'map-1',
    mapHash: 'map-hash',
    rulesetId: 'ruleset-1',
    rulesetHash: 'ruleset-hash',
    phase: running
        ? MultiplayerMatchPhase.running
        : MultiplayerMatchPhase.lobby,
    hostPlayerId: 'player-1',
    startedAt: running ? DateTime.utc(2026) : null,
    revision: revision,
    eventOffset: eventOffset,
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
      isCurrentUser: currentPlayerId == 'player-1',
    ),
    MultiplayerLobbyParticipantView(
      country: 'germany',
      colorValue: 0xff24608b,
      playerId: 'player-2',
      name: 'Player two',
      kind: 'human',
      isHost: false,
      isClaimed: guestClaimed,
      isConnected: guestClaimed,
      isReady: true,
      isCurrentUser: currentPlayerId == 'player-2',
    ),
  ],
  canStart: !running && ready && guestClaimed && currentPlayerId == 'player-1',
);

final class _Documents implements MultiplayerMatchDocumentSource {
  MultiplayerMatchSetupView? lastSetup;

  @override
  Future<MultiplayerMatchDocuments> load(
    MultiplayerMatchSetupView setup,
  ) async {
    lastSetup = setup;
    return MultiplayerMatchDocuments(
      visibility: setup.visibility,
      name: setup.name,
      mapId: 'map-1',
      mapDocument: '{}',
      scenarioDocument: '{}',
      rulesetId: 'ruleset-1',
      matchIdentityDocument: '{}',
      fogEnabled: true,
      creatorPlayerId: 'player-1',
    );
  }
}
