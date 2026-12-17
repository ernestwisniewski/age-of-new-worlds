import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/network_game_session_port.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  const setup = NetworkMatchSetupView(
    matchId: 'match-7',
    playerId: 'player-2',
    mapId: 'dravonia',
    mapHash: 'map-hash',
    rulesetId: 'aonw-standard',
    rulesetHash: 'ruleset-hash',
  );

  test('opens a network match through the shared map state', () async {
    final scene = testMapScene();
    final network = _NetworkGameSession(scene);
    final gameplay = FakeGameSession.success(scene);
    final coordinator = MapCoordinator(
      capabilities: testGameSessionCapabilities(
        gameplay,
      ).withNetworkGame(network),
    );
    addTearDown(coordinator.dispose);

    coordinator.readInitialMapViewMode = () async => MapViewMode.tile;
    final opened = await coordinator.startNetworkMatch(setup);

    expect(opened, isTrue);
    final identity = coordinator.clientSessionIdentity!;
    expect(identity.restoreKey, 'online:match-7');
    expect(network.setups.single.matchId, 'match-7');
    expect(network.setups.single.playerId, 'player-2');
    expect((coordinator.state as GameSessionReady).scene, same(scene));
    expect(
      (coordinator.state as GameSessionReady).interaction.viewMode,
      MapViewMode.tile,
    );
    coordinator.readInitialMapViewMode = () async => MapViewMode.graphic;
    expect(await coordinator.reconnectNetworkMatch(), isTrue);
    expect(coordinator.clientSessionIdentity, same(identity));
    expect(
      (coordinator.state as GameSessionReady).interaction.viewMode,
      MapViewMode.tile,
    );
  });

  test('fails closed when network gameplay is not composed', () async {
    final gameplay = FakeGameSession.success(testMapScene());
    final coordinator = MapCoordinator(
      capabilities: testGameSessionCapabilities(gameplay),
      diagnosticReporter: (_, _, _) {},
    );
    addTearDown(coordinator.dispose);

    final opened = await coordinator.startNetworkMatch(setup);

    expect(opened, isFalse);
    expect(coordinator.state, isA<GameSessionFailure>());
  });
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
