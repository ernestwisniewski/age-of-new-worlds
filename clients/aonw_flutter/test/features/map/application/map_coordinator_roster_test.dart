import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_session_port.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  final entry = LocalGameCatalog.hotseatEntries.first;

  test('allows occupied seats to be a subset of the map roster', () async {
    final session = FakeGameSession.success(testMapScene());
    final coordinator = MapCoordinator(
      capabilities: testGameSessionCapabilities(session),
    );
    addTearDown(coordinator.dispose);
    final setup = _setup(entry, ['player-1', 'player-4']);
    expect(await coordinator.startLocalMatch(entry, setup), isTrue);
    expect(session.lastLocalMatchSetup, same(setup));
  });

  test('rejects a lone player or seats outside the map before start', () {
    final session = FakeGameSession.success(testMapScene());
    final coordinator = MapCoordinator(
      capabilities: testGameSessionCapabilities(session),
    );
    addTearDown(coordinator.dispose);
    for (final ids in [
      ['player-1'],
      ['player-1', 'player-5'],
    ]) {
      expect(
        () => coordinator.startLocalMatch(entry, _setup(entry, ids)),
        throwsArgumentError,
      );
    }
    expect(session.lastLocalMatchSetup, isNull);
  });
}

LocalMatchSetupView _setup(LocalGameCatalogEntryView entry, List<String> ids) =>
    LocalMatchSetupView(
      assets: entry.assets,
      participants: [
        for (var index = 0; index < ids.length; index++)
          LocalParticipantSetupView(
            id: ids[index],
            name: 'Player ${index + 1}',
            colorValue: 0xff000000 + index,
            country: LocalPlayerCountryView.values[index],
            control: LocalPlayerControlView.human,
          ),
      ],
      fogEnabled: true,
    );
