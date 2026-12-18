import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/infrastructure/player_map_view_mapper.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_victory_view.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

part 'player_map_view_mapper_fixture.dart';
part 'player_economy_view_mapper_cases.dart';
part 'resource_inventory_mapper_cases.dart';
part 'player_victory_view_mapper_cases.dart';
part 'victory_guidance_mapper_cases.dart';
part 'stored_unit_route_mapper_cases.dart';

void main() {
  const mapper = PlayerMapViewMapper();
  registerPlayerEconomyViewMapperCases(mapper);
  registerResourceInventoryMapperCases(mapper);
  registerPlayerVictoryViewMapperCases(mapper);
  registerVictoryGuidanceMapperCases(mapper);
  registerStoredUnitRouteCases(mapper);

  test('maps the complete recipient-safe unit snapshot', () {
    final map = testMapScene().map;
    final player = mapper.fromWire(
      _snapshot([
        _unit('unit-a', col: 1, row: 0),
        _unit('unit-b', col: 2, row: 1),
      ], economy: _economy(gold: 73, warWeariness: 5, stabilityNet: -4)),
      map: map,
      actorPlayerId: 'player-1',
    );

    expect(player.stamp.mapHash, map.contentHash);
    expect(player.stamp.revision, 7);
    expect(player.turn, 7);
    expect(player.turnMode, MatchTurnModeView.sequential);
    expect(player.participants.map((participant) => participant.id), [
      'player-1',
      'player-2',
    ]);
    expect(player.participants.first.name, 'Player One');
    expect(player.participants.first.colorValue, 0xff000000);
    expect(
      player.participants.first.country,
      MatchParticipantCountryView.poland,
    );
    expect(player.participants.last.kind, MatchParticipantKindView.ai);
    expect(player.fog.enabled, isTrue);
    expect(player.economy.gold, 73);
    expect(player.economy.warWeariness, 5);
    expect(player.economy.stabilityNet, -4);
    expect(player.economy.stockpiledAmountFor(MapResource.oil), 2);
    expect(player.economy.outputPerTurnFor(MapResource.oil), 0);
    expect(
      player.fog.visibilityAt((col: 0, row: 0)),
      MapFogVisibilityView.discovered,
    );
    expect(
      player.fog.visibilityAt((col: 1, row: 0)),
      MapFogVisibilityView.visible,
    );
    expect(
      player.fog.visibilityAt((col: 2, row: 0)),
      MapFogVisibilityView.hidden,
    );
    expect(player.turnView.ownState, RecipientTurnStateView.active);
    expect(player.turnView.ownSubmitted, isFalse);
    expect(player.turnView.requiredSubmissionCount, 1);
    expect(player.turnView.submittedCount, 0);
    expect(player.turnView.outcome.condition, GameOutcomeConditionView.ongoing);
    expect(player.turnView.canEndTurn, isTrue);
    expect(player.units.map((unit) => unit.id), ['unit-a', 'unit-b']);
    expect(player.units.first.kind, VisibleUnitKind.commander);
    expect(player.units.first.posture, VisibleUnitPosture.active);
    expect(player.units.first.movementUnits, 12);
    expect(player.units.first.hitPoints, 7);
    expect(player.units.first.maximumHitPoints, 10);
  });

  test('maps recipient-owned research progress and science evidence', () {
    final player = mapper.fromWire(
      _snapshot(const [], cities: [_city()], research: _research()),
      map: testMapScene().map,
      actorPlayerId: 'player-1',
    );

    expect(
      player.cities.single.ownedDetails!.architecture,
      CityArchitectureView.industryModern,
    );
    expect(player.research.activeTechnologyId, 'agriculture');
    expect(player.research.dominantEra, PlayerTechnologyEraView.specialization);
    expect(player.research.activeProgress, 4);
    expect(player.research.activeEffectiveCost, 20);
    expect(player.research.scienceOverflow, 1);
    expect(player.research.sciencePerTurn, 5);
    expect(player.research.scienceByCityId, {'city-a': 5});
    expect(player.research.scienceSources.single.cityId, 'city-a');
    expect(
      player.research.scienceSources.single.kind,
      PlayerScienceYieldSourceKindView.cityScience,
    );
  });

  test('rejects inconsistent or unowned research evidence', () {
    expect(
      () => mapper.fromWire(
        _snapshot(
          const [],
          cities: [_city()],
          research: _research(activeProgress: null),
        ),
        map: testMapScene().map,
        actorPlayerId: 'player-1',
      ),
      throwsFormatException,
    );
    expect(
      () => mapper.fromWire(
        _snapshot(const [], research: _research()),
        map: testMapScene().map,
        actorPlayerId: 'player-1',
      ),
      throwsFormatException,
    );
  });

  test('requires the active actor to belong to the public roster', () {
    expect(
      () => mapper.fromWire(
        _snapshot(const []),
        map: testMapScene().map,
        actorPlayerId: 'missing-player',
      ),
      throwsFormatException,
    );
  });

  test(
    'indexes controlled logistics details without inventing foreign data',
    () {
      final player = mapper.fromWire(
        _snapshot([
          _unit(
            'unit-a',
            ownedDetails: const AonwOwnedUnitDetails(
              canOfferCityFounding: false,
              canExcavateArtifact: false,
              canStoreArtifact: false,
              army: [AonwArmyTroop(kind: AonwTroopKind.archer, count: 2)],
              queuedPath: AonwQueuedMovePath(
                stepTurns: [1, 1],
                roadStepIndices: [],
                target: AonwCoordinate(col: 1, row: 0),
                steps: _storedRouteSteps,
              ),
              merchantTradeRoute: AonwMerchantTradeRoute(
                stepTurns: [1, 1],
                roadStepIndices: [],
                originCityId: 'city-a',
                destinationCityId: 'city-b',
                steps: _storedRouteSteps,
                transportNetworkFingerprint: 'road-network',
              ),
              workerJob: null,
              cityFoundingJob: null,
              workerAssignment: null,
              excavatingArtifactId: null,
              workerBuildCharges: 0,
              experiencePoints: 0,
            ),
          ),
          _unit('unit-b', ownerPlayerId: 'player-2'),
        ]),
        map: testMapScene().map,
        actorPlayerId: 'player-1',
      );

      final controlled = player.controlledUnitById('unit-a')!;
      expect(controlled.army.single.count, 2);
      expect(controlled.queuedTarget, (col: 1, row: 0));
      expect(controlled.merchantRouteDestinationCityId, 'city-b');
      expect(player.controlledUnitById('unit-b'), isNull);
      expect(player.units.last.army, isEmpty);
      expect(player.unitsAt((col: 0, row: 0)), hasLength(2));
    },
  );

  test('rejects a snapshot for another map', () {
    final map = testMapScene();

    expect(
      () => mapper.fromWire(
        _snapshot([], mapHash: 'd' * 64),
        map: map.map,
        actorPlayerId: 'player-1',
      ),
      throwsFormatException,
    );
  });

  test('rejects a non-positive authoritative turn', () {
    final map = testMapScene().map;
    final snapshot = _snapshot([]);
    final invalid = AonwPlayerViewSnapshot(
      stamp: snapshot.stamp,
      turn: 0,
      turnMode: snapshot.turnMode,
      participants: snapshot.participants,
      fog: snapshot.fog,
      economy: snapshot.economy,
      research: snapshot.research,
      victory: snapshot.victory,
      outcome: snapshot.outcome,
      turnLifecycle: snapshot.turnLifecycle,
      pendingAction: snapshot.pendingAction,
      cityFoundingDraft: snapshot.cityFoundingDraft,
      diplomacy: snapshot.diplomacy,
      units: snapshot.units,
      cities: snapshot.cities,
      artifacts: snapshot.artifacts,
      fieldImprovements: snapshot.fieldImprovements,
      roads: snapshot.roads,
    );

    expect(
      () => mapper.fromWire(invalid, map: map, actorPlayerId: 'player-1'),
      throwsFormatException,
    );
  });

  test('rejects unordered, duplicated, or out-of-map units', () {
    final map = testMapScene().map;

    expect(
      () => mapper.fromWire(
        _snapshot([_unit('unit-b'), _unit('unit-a')]),
        map: map,
        actorPlayerId: 'player-1',
      ),
      throwsFormatException,
    );
    expect(
      () => mapper.fromWire(
        _snapshot([_unit('unit-a'), _unit('unit-a')]),
        map: map,
        actorPlayerId: 'player-1',
      ),
      throwsFormatException,
    );
    expect(
      () => mapper.fromWire(
        _snapshot([_unit('unit-a', col: 99)]),
        map: map,
        actorPlayerId: 'player-1',
      ),
      throwsFormatException,
    );
  });

  test('maps an engine-owned pending action without deriving its rules', () {
    final map = testMapScene().map;
    final player = mapper.fromWire(
      _snapshot(
        [_unit('unit-a')],
        pendingAction: const AonwPendingWorkerActionSelection(
          unitId: 'unit-a',
          improvement: AonwFieldImprovementKind.farm,
        ),
      ),
      map: map,
      actorPlayerId: 'player-1',
    );

    final pending = player.pendingAction;
    expect(pending, isA<PendingWorkerActionSelectionView>());
    expect(
      (pending! as PendingWorkerActionSelectionView).improvement,
      FieldImprovementKind.farm,
    );
  });

  test('maps worker progress and recipient-safe infrastructure exactly', () {
    final player = mapper.fromWire(
      _snapshot(
        [
          _unit(
            'worker-a',
            kind: AonwUnitKind.worker,
            ownedDetails: const AonwOwnedUnitDetails(
              canOfferCityFounding: false,
              canExcavateArtifact: false,
              canStoreArtifact: false,
              army: [],
              queuedPath: null,
              merchantTradeRoute: null,
              workerJob: AonwFieldImprovementJobView(
                target: AonwCoordinate(col: 0, row: 0),
                improvement: AonwFieldImprovementKind.farm,
                remainingTurns: 2,
                totalTurns: 3,
              ),
              cityFoundingJob: null,
              workerAssignment: AonwCoordinate(col: 1, row: 0),
              excavatingArtifactId: null,
              workerBuildCharges: 1,
              experiencePoints: 0,
            ),
          ),
        ],
        fieldImprovements: const [
          AonwFieldImprovementView(
            coordinate: AonwCoordinate(col: 1, row: 0),
            improvement: AonwFieldImprovementKind.mine,
            ownedByRecipient: true,
          ),
        ],
        roads: const [
          AonwRoadView(
            coordinate: AonwCoordinate(col: 2, row: 1),
            condition: AonwTransportCondition.pillaged,
          ),
        ],
      ),
      map: testMapScene().map,
      actorPlayerId: 'player-1',
    );

    final worker = player.controlledUnitById('worker-a')!;
    expect(worker.workerBuildCharges, 1);
    expect(worker.workerAssignment, (col: 1, row: 0));
    expect(worker.workerJob, isA<FieldImprovementJobView>());
    expect(worker.workerJob!.remainingTurns, 2);
    expect(
      player.fieldImprovementAt((col: 1, row: 0))?.improvement,
      FieldImprovementKind.mine,
    );
    expect(player.fieldImprovementAt((col: 1, row: 0))?.eraColumn, 0);
    expect(
      player.roadAt((col: 2, row: 1))?.condition,
      TransportConditionView.pillaged,
    );
  });

  test('city base health follows the session ruleset for either owner', () {
    final foreign = AonwPlayerCityView(
      id: 'foreign',
      ownerPlayerId: 'player-2',
      name: 'Port',
      center: const AonwCoordinate(col: 1, row: 0),
      visibleControlledHexes: const [AonwCoordinate(col: 1, row: 0)],
      hitPoints: 12,
      ownedDetails: null,
    );
    for (final (hash, base) in [(_standardRulesetHash, 16), ('d' * 64, null)]) {
      final player = mapper.fromWire(
        _snapshot(const [], rulesetHash: hash, cities: [_city(), foreign]),
        map: testMapScene().map,
        actorPlayerId: 'player-1',
      );
      expect(player.cities.map((city) => city.baseHitPoints), [base, base]);
      expect(player.cities.map((city) => city.hitPoints), [10, 12]);
      expect(player.cities.last.ownedDetails, isNull);
    }
  });

  test('rejects private city details belonging to another recipient', () {
    expect(
      () => mapper.fromWire(
        _snapshot(const [], cities: [_city(ownerPlayerId: 'player-2')]),
        map: testMapScene().map,
        actorPlayerId: 'player-1',
      ),
      throwsFormatException,
    );
  });

  test('maps the complete owned city production snapshot exactly', () {
    final player = mapper.fromWire(
      _snapshot(const [], cities: [_city()]),
      map: testMapScene().map,
      actorPlayerId: 'player-1',
    );

    final details = player.controlledCityById('city-a')!.ownedDetails!;
    expect(details.buildings, ['workshop']);
    expect(details.wonders, ['greatLibrary']);
    expect(details.productionOverflow, 3);
    expect(details.specialization, 'industry');
    expect(details.productionQueue?.targetKind, 'unit');
    expect(details.productionQueue?.target, 'tank');
    expect(details.productionQueue?.investedProduction, 7);
    expect(details.productionQueue?.resourceAllocation, {MapResource.oil: 2});
  });

  test('maps exact artifact locations and diplomacy counterparts', () {
    final player = mapper.fromWire(
      _snapshot(
        [_unit('unit-a', carriedArtifactId: 'artifact-b')],
        artifacts: const [
          AonwPlayerArtifactView(
            id: 'artifact-a',
            type: AonwWorldArtifactType.ancientImperialCrown,
            location: AonwMapArtifactLocation(AonwCoordinate(col: 2, row: 1)),
          ),
          AonwPlayerArtifactView(
            id: 'artifact-b',
            type: AonwWorldArtifactType.heroSword,
            location: AonwCarriedArtifactLocation('unit-a'),
          ),
        ],
        diplomacy: _diplomacy(const ['player-2']),
      ),
      map: testMapScene().map,
      actorPlayerId: 'player-1',
    );

    expect(
      player.artifactById('artifact-a')?.location,
      isA<MapArtifactLocationView>(),
    );
    expect(player.artifactsAt((col: 0, row: 0)), hasLength(1));
    expect(player.units.single.carriedArtifactId, 'artifact-b');
    expect(player.diplomaticCounterpartPlayerIds, ['player-2']);
  });

  test('rejects inconsistent artifact and diplomacy references', () {
    final map = testMapScene().map;
    const carried = AonwPlayerArtifactView(
      id: 'artifact-a',
      type: AonwWorldArtifactType.heroSword,
      location: AonwCarriedArtifactLocation('unit-a'),
    );

    expect(
      () => mapper.fromWire(
        _snapshot([_unit('unit-a')], artifacts: const [carried]),
        map: map,
        actorPlayerId: 'player-1',
      ),
      throwsFormatException,
    );
    expect(
      () => mapper.fromWire(
        _snapshot(
          const [],
          diplomacy: _diplomacy(const ['player-2', 'player-2']),
        ),
        map: map,
        actorPlayerId: 'player-1',
      ),
      throwsFormatException,
    );
  });

  test(
    'rejects pending actions for an uncontrolled unit or invalid target',
    () {
      final map = testMapScene().map;

      expect(
        () => mapper.fromWire(
          _snapshot(
            [_unit('unit-a')],
            pendingAction: const AonwPendingUnitTurnSkip(
              unitId: 'unit-b',
              restoreMovementUnits: 4,
            ),
          ),
          map: map,
          actorPlayerId: 'player-1',
        ),
        throwsFormatException,
      );
      expect(
        () => mapper.fromWire(
          _snapshot(
            [_unit('unit-a')],
            pendingAction: const AonwPendingAttackTargeting(
              unitId: 'unit-a',
              defender: AonwCoordinate(col: 99, row: 99),
            ),
          ),
          map: map,
          actorPlayerId: 'player-1',
        ),
        throwsFormatException,
      );
    },
  );
}
