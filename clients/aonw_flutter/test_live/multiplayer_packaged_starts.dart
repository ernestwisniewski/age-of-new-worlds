part of 'multiplayer_server_test.dart';

Future<void> _verifyPackagedStarts(
  ServerpodMultiplayerSession owner,
  ServerpodMultiplayerSession guest,
  ServerConnectionConfig config,
  _MemoryTokenStore tokens,
  String guestId,
) async {
  final assets = _FileAssetBundle();
  final source = AssetMultiplayerMatchDocumentSource(assets: assets);
  for (final entry in LocalGameCatalog.entries) {
    final documents = await source.load(
      MultiplayerMatchSetupView(
        mapId: entry.mapId,
        creatorCountry: 'poland',
        fogEnabled: true,
      ),
    );
    final started = await _startLobby(owner, guest, _duel(documents));
    final match = started.match;
    expect(match.mapId, entry.mapId);
    final host = owner.openGameTransport(networkMatchForLobby(started));
    addTearDown(host.close);
    final visitor = guest.openGameTransport(
      networkMatchForLobby(await guest.lobby(match.matchId)),
    );
    addTearDown(visitor.close);
    final before = await _privateSnapshot(host, 'player-1');
    final other = await _privateSnapshot(visitor, 'player-2');
    expect(other.stamp.stateDigest, before.stamp.stateDigest);

    // Destroy the guest client before the owner acts. Only the persisted
    // refresh token survives across connections.
    await visitor.close();
    await guest.close();
    const founder = 'player-1-settler';
    final options = await _query<AonwCityFoundingOptionsResult>(
      host,
      AonwCityRequest.foundingOptions(
        expectedRevision: before.stamp.revision,
        founderUnitId: founder,
      ),
    );
    final selected = options.selectedControlledHexes;
    final result = await _command(
      host,
      AonwCityRequest.found(
        expectedRevision: before.stamp.revision,
        founderUnitId: founder,
        controlledHexes: [
          ...selected,
          ...options.availableControlledHexes.take(
            options.requiredControlledHexes - selected.length,
          ),
        ],
      ),
    );
    final after = await _privateSnapshot(host, 'player-1');
    final settler = after.units.singleWhere((unit) => unit.id == founder);
    expect(settler.ownedDetails!.cityFoundingJob?.remainingTurns, 1);
    expect(after.stamp.revision, greaterThan(before.stamp.revision));
    expect(after.stamp.stateDigest, result.stamp.stateDigest);
    await host.close();

    guest = ServerpodMultiplayerSession(config: config, tokenStore: tokens);
    addTearDown(guest.close);
    expect((await guest.restoreAccount())?.userId, guestId);
    final setup = networkMatchForLobby(await guest.lobby(match.matchId));
    expect(setup.matchId, match.matchId);
    expect(setup.playerId, 'player-2');
    expect(setup.mapHash, match.mapHash);
    expect(setup.rulesetHash, match.rulesetHash);
    final gameplay = EngineGameSessionGateway(assets: assets);
    try {
      final restored = await ServerpodGameSessionGateway(
        gameplay: gameplay,
        multiplayer: guest,
      ).startNetworkMatch(setup);
      expect(restored.map.mapId, entry.mapId);
      expect(restored.player.actorPlayerId, setup.playerId);
      expect(restored.player.stamp.revision, after.stamp.revision);
      expect(restored.player.stamp.stateDigest, after.stamp.stateDigest);
      expect(restored.player.controlledUnitById(founder), isNull);
      expect(
        restored.player
            .controlledUnitById('player-2-settler')
            ?.canOfferCityFounding,
        isTrue,
      );
    } finally {
      await gameplay.close();
    }
  }
}

Future<AonwPlayerViewSnapshot> _privateSnapshot(
  AonwEngineSession transport,
  String playerId,
) async {
  final snapshot = (await transport.send(
    AonwClientRequest.snapshot(),
  )).require<AonwSnapshotResponse>().snapshot;
  expect(snapshot.fog.enabled, isTrue);
  expect(
    snapshot.units
        .where((unit) => unit.ownedDetails != null)
        .map((unit) => unit.id),
    unorderedEquals(['$playerId-warrior', '$playerId-settler']),
  );
  return snapshot;
}

// Leave packaged terrain and scenario byte-for-byte intact. A lobby requires
// every human in its match identity to be present before the host may start.
MultiplayerMatchDocuments _duel(MultiplayerMatchDocuments source) {
  final identity =
      jsonDecode(source.matchIdentityDocument) as Map<String, dynamic>;
  identity['participants'] = (identity['participants'] as List)
      .take(2)
      .toList();
  return MultiplayerMatchDocuments(
    mapId: source.mapId,
    mapDocument: source.mapDocument,
    scenarioDocument: source.scenarioDocument,
    rulesetId: source.rulesetId,
    matchIdentityDocument: jsonEncode(identity),
    fogEnabled: source.fogEnabled,
    creatorPlayerId: source.creatorPlayerId,
  );
}
