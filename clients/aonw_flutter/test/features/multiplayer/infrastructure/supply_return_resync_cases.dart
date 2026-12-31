part of 'server_projection_decoder_test.dart';

void _supplyReturnResyncCases(NetworkMatchSetupView setup) {
  test(
    'resync restores a private stop without a turn receipt or a command',
    () async {
      var reconnected = false;
      final transport = ServerpodGameTransport(
        setup: setup,
        resync: (id) async {
          if (!reconnected) {
            throw const MultiplayerSessionException(
              code: 'connection_interrupted',
              message: 'Connection interrupted.',
              retryable: true,
            );
          }
          final snapshot = _snapshot(7)..['units'] = [_haltedGuard()];
          return server.GameResync(
            matchId: id,
            playerId: setup.playerId,
            eventOffset: 10,
            snapshotJson: jsonEncode(snapshot),
          );
        },
        query: (_) => throw StateError('Unexpected query'),
        command: (_) => throw StateError('Unexpected command'),
        reconnect: () async {
          reconnected = true;
        },
      );
      addTearDown(transport.close);
      final response = await transport.send(AonwClientRequest.snapshot());
      final snapshot = response.require<AonwSnapshotResponse>().snapshot;
      final guard = snapshot.units.single;
      expect(guard.ownerPlayerId, setup.playerId);
      expect(
        guard.ownedDetails?.supplyReturnStop,
        AonwSupplyReturnStop.blockade,
      );
      expect(guard.ownedDetails?.queuedPath, isNull);
      expect(guard.movementUnits, 6);
    },
  );

  test('a resync cannot attach a stop to a fortified unit', () {
    final unit = _haltedGuard()..['posture'] = 'fortified';
    expect(() => AonwPlayerUnitView.fromJson(unit), throwsFormatException);
  });
}

Map<String, Object?> _haltedGuard() => {
  'id': 'guard',
  'ownerPlayerId': 'player-1',
  'kind': 'warrior',
  'name': 'Guard',
  'coordinate': {'col': 0, 'row': 0},
  'movementUnits': 6,
  'posture': 'active',
  'hitPoints': 4,
  'maximumHitPoints': 10,
  'carriedArtifactId': null,
  'threatenedHexes': <Object?>[],
  'ownedDetails': {
    'needsArmySupply': true,
    'supplyReturnStop': 'blockade',
    'canOfferCityFounding': false,
    'canExcavateArtifact': false,
    'canStoreArtifact': false,
    'army': <Object?>[],
    'queuedPath': null,
    'merchantTradeRoute': null,
    'workerJob': null,
    'cityFoundingJob': null,
    'workerAssignment': null,
    'excavatingArtifactId': null,
    'workerBuildCharges': 0,
    'experiencePoints': 0,
  },
};
