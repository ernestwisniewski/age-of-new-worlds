import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/infrastructure/unit_action_options_view_mapper.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

part 'active_unit_order_view_mapper_cases.dart';
part 'army_supply_map_view_mapper_cases.dart';
part 'army_supply_view_mapper_cases.dart';

void main() {
  const mapper = UnitActionOptionsViewMapper();
  _activeUnitOrderMapperCases();
  _armySupplyMapperCases();
  _armySupplyMapMapperCases();
  _roadActionMapperCases();
  _improvementActionCases();

  test(
    'maps authoritative blockers, cancel state and exact movement scale',
    () {
      final result = mapper.options(
        _wire(
          canFortify: false,
          fortifyBlocker: AonwCommandRejectionCode.unitBusy,
        ),
        unitId: 'preview-commander',
        expectedPlayer: _player(),
        map: testMapScene().map,
      );
      expect(result.canFortify, isFalse);
      expect(
        result.fortifyRejectionCode,
        UnitRoutineActionRejectionCodeView.unitBusy,
      );
      expect(result.canSkip, isTrue);
      expect(result.canCancel, isTrue);
      expect(result.canHeal, isFalse);
      expect(result.hitPoints, 8);
      expect(result.maximumHitPoints, 8);
      expect(result.activeOrder, isNull);
      expect(result.queuedMove, isNull);
      expect(result.isTurnSkipped, isTrue);
      expect(result.hasCancelableOrder, isTrue);
      expect(result.movementUnits, 7);
      expect(result.maximumMovementUnits, 12);
      expect(result.movementUnitsPerPoint, 2);
    },
  );

  for (final field in [
    'unit',
    'revision',
    'stateDigest',
    'mapHash',
    'rulesetHash',
  ]) {
    test('rejects options for a different $field', () {
      expect(
        () => mapper.options(
          _wire(
            supply: _citySupply(),
            unitId: field == 'unit' ? 'another-unit' : 'preview-commander',
            stamp: AonwSessionStamp(
              revision: field == 'revision' ? 1 : 0,
              stateDigest: field == 'stateDigest' ? 'd' * 64 : 'b' * 64,
              mapHash: field == 'mapHash' ? 'd' * 64 : 'a' * 64,
              rulesetHash: field == 'rulesetHash' ? 'd' * 64 : 'c' * 64,
            ),
          ),
          unitId: 'preview-commander',
          expectedPlayer: _player(),
          map: testMapScene().map,
        ),
        throwsFormatException,
      );
    });
  }

  test('fails closed for inconsistent or unrelated affordance blockers', () {
    for (final wire in [
      _wire(canFortify: false),
      _wire(fortifyBlocker: AonwCommandRejectionCode.unitBusy),
      _wire(
        canFortify: false,
        fortifyBlocker: AonwCommandRejectionCode.movePathNotFound,
      ),
    ]) {
      expect(
        () => mapper.options(
          wire,
          unitId: 'preview-commander',
          expectedPlayer: _player(),
          map: testMapScene().map,
        ),
        throwsFormatException,
      );
    }
  });

  test('rejects a health query that conflicts with disclosed wounds', () {
    final unit = testVisibleUnit(hitPoints: 3, maximumHitPoints: 8);
    final scene = testMapScene(units: [unit]);
    expect(
      () => mapper.options(
        _wire(),
        unitId: unit.id,
        expectedPlayer: scene.player,
        map: scene.map,
      ),
      throwsFormatException,
    );
  });

  test('rejects zero movement scale instead of calculating display units', () {
    expect(
      () => mapper.options(
        _wire(scale: 0),
        unitId: 'preview-commander',
        expectedPlayer: _player(),
        map: testMapScene().map,
      ),
      throwsFormatException,
    );
  });

  test(
    'rejects options after the actor no longer controls the requested unit',
    () {
      final player = PlayerMapView.preview(
        actorPlayerId: 'another-player',
        stamp: testSessionStamp(),
        turn: 1,
        pendingAction: null,
        units: [testVisibleUnit()],
      );
      expect(
        () => mapper.options(
          _wire(supply: _citySupply()),
          unitId: 'preview-commander',
          expectedPlayer: player,
          map: testMapScene().map,
        ),
        throwsFormatException,
      );
    },
  );
}

AonwUnitActionOptionsResult _wire({
  String unitId = 'preview-commander',
  AonwSessionStamp? stamp,
  bool canFortify = true,
  bool canPillageRoad = false,
  AonwImprovementImpact? improvementImpact,
  bool canRepairRoad = false,
  AonwCommandRejectionCode? fortifyBlocker,
  bool canCancel = true,
  AonwCommandRejectionCode? cancelBlocker,
  bool canHeal = false,
  AonwArmySupply? supply,
  AonwArmySupplyMap? supplyMap,
  AonwCommandRejectionCode? jobBlocker =
      AonwCommandRejectionCode.workerJobNotActive,
  AonwCommandRejectionCode? assignmentBlocker =
      AonwCommandRejectionCode.workerAssignmentNotActive,
  AonwQueuedUnitMove? queuedMove,
  bool hasCancelableOrder = true,
  bool isTurnSkipped = true,
  int? maximumMovementUnits = 12,
  int scale = 2,
}) => AonwUnitActionOptionsResult(
  stamp:
      stamp ??
      AonwSessionStamp(
        revision: 0,
        stateDigest: 'b' * 64,
        mapHash: 'a' * 64,
        rulesetHash: 'c' * 64,
      ),
  unitId: unitId,
  canFortify: canFortify,
  canPillageRoad: canPillageRoad,
  improvementImpact: improvementImpact,
  canRepairRoad: canRepairRoad,
  roadImpact: canPillageRoad || canRepairRoad ? (cities: 2, units: 1) : null,
  canSkip: true,
  canCancel: canCancel,
  canHeal: canHeal,
  supply: supply,
  supplyMap: supplyMap,
  hitPoints: canHeal ? 4 : 8,
  maximumHitPoints: 8,
  workerJobCancelRejectionCode: jobBlocker,
  workerAssignmentCancelRejectionCode: assignmentBlocker,
  queuedMove: queuedMove,
  fortifyRejectionCode: fortifyBlocker,
  skipRejectionCode: null,
  cancelRejectionCode: cancelBlocker,
  isTurnSkipped: isTurnSkipped,
  hasCancelableOrder: hasCancelableOrder,
  movementUnits: 7,
  maximumMovementUnits: maximumMovementUnits,
  movementUnitsPerPoint: scale,
  attack: const AonwUnitAttackOptions(
    supportsAttack: false,
    rejectionCode: AonwCommandRejectionCode.attackerCannotAttack,
    targets: [],
  ),
);

PlayerMapView _player() => testMapScene(units: [testVisibleUnit()]).player;

void _roadActionMapperCases() {
  for (final (kind, condition, action) in [
    (
      VisibleUnitKind.worker,
      TransportConditionView.pillaged,
      UnitActionKindView.repairRoad,
    ),
    (
      VisibleUnitKind.warrior,
      TransportConditionView.operational,
      UnitActionKindView.pillageRoad,
    ),
  ]) {
    test('only maps ${action.name} on the expected road', () {
      final unit = testVisibleUnit(kind: kind, movementUnits: 7);
      UnitActionOptionsView map({
        bool repair = false,
        bool pillage = false,
        bool missing = false,
        bool? ownedDamage,
        RoadNetworkStatusView? network,
      }) {
        final scene = testMapScene(
          units: [unit],
          roads: [
            if (!missing)
              RoadView(
                coordinate: unit.coordinate,
                condition: condition,
                ownedDamage:
                    ownedDamage ?? condition == TransportConditionView.pillaged,
                network: network,
              ),
          ],
        );
        return const UnitActionOptionsViewMapper().options(
          _wire(
            canPillageRoad: pillage,
            canRepairRoad: repair,
            isTurnSkipped: false,
            hasCancelableOrder: false,
          ),
          unitId: unit.id,
          expectedPlayer: scene.player,
          map: scene.map,
        );
      }

      final repair = action == UnitActionKindView.repairRoad;
      expect(map().roadAction, isNull);
      expect(map(repair: repair, pillage: !repair).permits(action), isTrue);
      expect(map(repair: repair, pillage: !repair).roadImpact, (
        cities: 2,
        units: 1,
      ));
      expect(
        () => map(repair: repair, pillage: !repair, ownedDamage: !repair),
        throwsFormatException,
      );
      expect(
        () => map(repair: !repair, pillage: repair),
        throwsFormatException,
      );
      expect(() => map(repair: true, pillage: true), throwsFormatException);
      expect(
        () => map(
          repair: repair,
          pillage: !repair,
          network: RoadNetworkStatusView.connected,
        ),
        throwsFormatException,
      );
      expect(
        () => map(repair: repair, pillage: !repair, missing: true),
        throwsFormatException,
      );
    });
  }
}

void _improvementActionCases() {
  for (final repair in [true, false]) {
    final action = repair
        ? UnitActionKindView.repairImprovement
        : UnitActionKindView.pillageImprovement;
    test('only maps ${action.name} on the expected improvement', () {
      UnitActionOptionsView map({
        bool? own,
        bool? damaged,
        bool missing = false,
        VisibleUnitKind? worker,
        FieldImprovementKind? site,
      }) {
        final unit = testVisibleUnit(
          kind:
              worker ??
              (repair ? VisibleUnitKind.worker : VisibleUnitKind.warrior),
          movementUnits: 7,
        );
        final scene = testMapScene(
          units: [unit],
          fieldImprovements: [
            if (!missing)
              FieldImprovementView(
                coordinate: unit.coordinate,
                improvement: site ?? FieldImprovementKind.bauxiteMine,
                ownedByRecipient: own ?? repair,
                pillaged: damaged ?? repair,
              ),
          ],
        );
        return const UnitActionOptionsViewMapper().options(
          _wire(
            isTurnSkipped: false,
            hasCancelableOrder: false,
            improvementImpact: AonwImprovementImpact(
              repair: repair,
              improvement: AonwFieldImprovementKind.bauxiteMine,
              yields: const AonwYieldValue(
                food: 0,
                production: 1,
                gold: 0,
                defense: 0,
              ),
              resource: repair ? AonwResourceType.aluminium : null,
              amountPerTurn: repair ? 1 : 0,
            ),
          ),
          unitId: unit.id,
          expectedPlayer: scene.player,
          map: scene.map,
        );
      }

      final options = map();
      expect(options.permits(action), isTrue);
      expect(options.improvementImpact?.yields.production, 1);
      expect(
        options.improvementImpact?.resource,
        repair ? MapResource.aluminium : null,
      );
      expect(options.improvementImpact?.amountPerTurn, repair ? 1 : 0);
      expect(() => map(missing: true), throwsFormatException);
      expect(() => map(own: !repair), throwsFormatException);
      expect(() => map(damaged: !repair), throwsFormatException);
      expect(() => map(site: FieldImprovementKind.farm), throwsFormatException);
      expect(
        () => map(
          worker: repair ? VisibleUnitKind.warrior : VisibleUnitKind.worker,
        ),
        throwsFormatException,
      );
    });
  }
}
