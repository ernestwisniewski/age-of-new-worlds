part of 'multiplayer_server_test.dart';

// Authored starting positions exercise real gameplay without bypassing commands.
MultiplayerMatchDocuments _gameplayDocuments(MultiplayerMatchDocuments base) {
  final map = jsonDecode(base.mapDocument) as Map<String, dynamic>;
  for (final tile in map['tiles'] as List<dynamic>) {
    (tile as Map<String, dynamic>)['terrainTags'] = ['plains'];
  }
  return MultiplayerMatchDocuments(
    mapId: base.mapId,
    mapDocument: jsonEncode(map),
    scenarioDocument: jsonEncode({
      'schemaVersion': 1,
      'scenarioId': 'flutter-http-gameplay',
      'mapId': base.mapId,
      'rulesetId': base.rulesetId,
      'initialUnits': [
        for (final (id, owner, kind, col, row) in [
          ('attacker', 'player-1', 'warrior', 1, 1),
          ('mover', 'player-1', 'warrior', 1, 4),
          ('founder', 'player-1', 'settler', 4, 4),
          ('defender', 'player-2', 'settler', 2, 1),
          ('commander', 'player-2', 'commander', 6, 0),
        ])
          {
            'id': id,
            'ownerPlayerId': owner,
            'kind': kind,
            'name': id,
            'col': col,
            'row': row,
          },
      ],
    }),
    rulesetId: base.rulesetId,
    matchIdentityDocument: base.matchIdentityDocument,
    fogEnabled: true,
    creatorPlayerId: base.creatorPlayerId,
  );
}

Future<int> _prepareGameplay(AonwEngineSession session, int revision) async {
  await _verifySupply(session, revision, AonwArmySupplyStatus.outOfRange);
  final founder = await _unitOptions(session, revision, 'founder');
  expect(founder.supply, isNull);
  expect(founder.supplyMap, isNull);
  final research = await _query<AonwResearchOptionsResult>(
    session,
    AonwResearchRequest.options(expectedRevision: revision),
  );
  revision = (await _command(
    session,
    AonwResearchRequest.select(
      expectedRevision: revision,
      technology: research.recommendations.first.technology,
    ),
  )).stamp.revision;
  final reachable = await _query<AonwReachableResult>(
    session,
    AonwClientRequest.reachable(expectedRevision: revision, unitId: 'mover'),
  );
  // End within the new city's radius, before it has a dispatch road.
  final target = reachable.tiles
      .firstWhere(
        (tile) => tile.coordinate.col == 2 && tile.coordinate.row == 4,
      )
      .coordinate;
  // This tile is reachable, but there is no supply network yet. The server
  // must reject a stale return without spending movement or a revision.
  final rejected = (await session.send(
    AonwClientRequest.returnToSupply(
      expectedRevision: revision,
      unitId: 'mover',
      targetCol: target.col,
      targetRow: target.row,
    ),
  )).require<AonwCommandResponse>().result;
  expect(rejected.rejection, AonwCommandRejectionCode.movePathNotFound);
  expect(rejected.stamp.revision, revision);
  expect(rejected.evidence, isNull);
  final movement = await _command(
    session,
    AonwClientRequest.moveUnit(
      expectedRevision: revision,
      unitId: 'mover',
      targetCol: target.col,
      targetRow: target.row,
    ),
  );
  expect(movement.evidence, isA<AonwUnitMovementEvidence>());
  revision = movement.stamp.revision;
  final preview = await _query<AonwCombatPreviewResult>(
    session,
    AonwClientRequest.combatPreview(
      expectedRevision: revision,
      attackerUnitId: 'attacker',
      defenderCol: 2,
      defenderRow: 1,
    ),
  );
  final attack = await _command(
    session,
    AonwClientRequest.attackHex(
      expectedRevision: revision,
      attackerUnitId: 'attacker',
      defenderCol: 2,
      defenderRow: 1,
      cityConquestAction: AonwCityConquestAction.capture,
    ),
  );
  final execution = (attack.evidence as AonwCombatEvidence).execution;
  expect(
    execution.preview.outgoingDamageMin,
    preview.preview.outgoingDamageMin,
  );
  expect(
    execution.preview.outgoingDamageMax,
    preview.preview.outgoingDamageMax,
  );
  revision = attack.stamp.revision;
  final founding = await _query<AonwCityFoundingOptionsResult>(
    session,
    AonwCityRequest.foundingOptions(
      expectedRevision: revision,
      founderUnitId: 'founder',
    ),
  );
  final controlled = [...founding.selectedControlledHexes];
  controlled.addAll(
    founding.availableControlledHexes.take(
      founding.requiredControlledHexes - controlled.length,
    ),
  );
  return (await _command(
    session,
    AonwCityRequest.found(
      expectedRevision: revision,
      founderUnitId: 'founder',
      controlledHexes: controlled,
    ),
  )).stamp.revision;
}

Future<void> _verifyFoundedCity(AonwEngineSession session, int revision) async {
  final snapshot = (await session.send(
    AonwClientRequest.snapshot(),
  )).require<AonwSnapshotResponse>().snapshot;
  expect(snapshot.stamp.revision, revision);
  expect(snapshot.research.activeTechnology, isNotNull);
  final mover = snapshot.units.singleWhere((unit) => unit.id == 'mover');
  expect(mover.ownedDetails?.needsArmySupply, isTrue);
  expect(mover.ownedDetails?.hasArmySupply, isFalse);
  await _verifySupply(session, revision, AonwArmySupplyStatus.noRoad);
  final city = snapshot.cities.singleWhere(
    (city) => city.ownerPlayerId == 'player-1',
  );
  expect(city.ownedDetails, isNotNull);
  final options = await _query<AonwCityWorkedHexOptionsResult>(
    session,
    AonwCityRequest.workedHexOptions(
      expectedRevision: revision,
      cityId: city.id,
    ),
  );
  expect(options.availableHexes, isNotEmpty);
  await _command(
    session,
    AonwCityRequest.toggleWorkedHex(
      expectedRevision: revision,
      cityId: city.id,
      targetCol: options.availableHexes.first.col,
      targetRow: options.availableHexes.first.row,
    ),
  );
}

Future<AonwUnitActionOptionsResult> _unitOptions(
  AonwEngineSession session,
  int revision,
  String unitId,
) => _query<AonwUnitActionOptionsResult>(
  session,
  AonwClientRequest.unitActionOptions(
    expectedRevision: revision,
    unitId: unitId,
  ),
);

Future<void> _verifySupply(
  AonwEngineSession session,
  int revision,
  AonwArmySupplyStatus status,
) async {
  final options = await _unitOptions(session, revision, 'mover');
  expect(options.stamp.revision, revision);
  expect(options.supply?.status, status);
  expect(options.supplyMap?.city, isEmpty);
  expect(options.supplyMap?.road, isEmpty);
  expect(options.supplyMap?.path, isEmpty);
  expect(options.supplyMap?.blockades, isEmpty);
  expect(options.supplyMap?.threatened, isEmpty);
  expect(options.supplyMap?.recovery, isNull);
}

Future<T> _query<T extends AonwQueryResult>(
  AonwEngineSession session,
  AonwClientRequest request,
) async =>
    (await session.send(request)).require<AonwQueryResponse>().result as T;

Future<AonwCommandResult> _command(
  AonwEngineSession session,
  AonwClientRequest request,
) async {
  final result = (await session.send(
    request,
  )).require<AonwCommandResponse>().result;
  expect(result.accepted, isTrue, reason: '${result.rejection}');
  return result;
}
