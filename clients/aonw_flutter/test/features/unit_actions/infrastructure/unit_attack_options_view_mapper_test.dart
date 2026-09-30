import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/infrastructure/unit_attack_options_view_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  const mapper = UnitAttackOptionsViewMapper();

  test(
    'maps engine order, coordinates and exact disclosed unit/city targets',
    () {
      final result = mapper.options(
        _wire(),
        map: testMapScene().map,
        player: _player(),
      );
      expect(result.canStartTargeting, isTrue);
      expect(result.supportsAttack, isTrue);
      expect(result.rejectionCode, isNull);
      expect(result.targets.map((value) => value.coordinate), [
        (col: 1, row: 0),
        (col: 2, row: 1),
      ]);
      expect(result.targets[0].target.kind, CombatTargetKindView.unit);
      expect(result.targets[0].target.id, 'enemy');
      expect(result.targets[1].target.kind, CombatTargetKindView.city);
      expect(result.targets[1].target.id, 'enemy-city');
      expect(() => result.targets.clear(), throwsUnsupportedError);
    },
  );

  test('maps lifecycle and attacker blockers without local legal rules', () {
    for (final code in [
      AonwCommandRejectionCode.matchFinished,
      AonwCommandRejectionCode.turnPlayerNotActive,
      AonwCommandRejectionCode.stateRevisionOverflow,
      AonwCommandRejectionCode.unitDefinitionMissing,
      AonwCommandRejectionCode.attackerExhausted,
    ]) {
      final result = mapper.options(
        AonwUnitAttackOptions(
          supportsAttack: true,
          canStartTargeting: false,
          rejectionCode: code,
          targets: const [],
        ),
        map: testMapScene().map,
        player: _player(),
      );
      expect(result.rejectionCode!.name, code.name);
      expect(result.targets, isEmpty);
    }
  });

  test('maps static support independently from the current native blocker', () {
    for (final supported in [false, true]) {
      final result = mapper.options(
        AonwUnitAttackOptions(
          supportsAttack: supported,
          canStartTargeting: false,
          rejectionCode: AonwCommandRejectionCode.attackerExhausted,
          targets: const [],
        ),
        map: testMapScene().map,
        player: _player(),
      );
      expect(result.supportsAttack, supported);
      expect(result.canStartTargeting, isFalse);
      expect(result.rejectionCode, CombatRejectionCodeView.attackerExhausted);
    }
  });

  test(
    'rejects target identities absent, friendly or at another coordinate',
    () {
      for (final player in [
        _player(enemyId: 'replacement'),
        _player(enemyOwner: 'preview-player'),
        _player(enemyCoordinate: (col: 0, row: 1)),
        _player(cityId: 'replacement-city'),
        _player(cityOwner: 'preview-player'),
        _player(cityCoordinate: (col: 1, row: 1)),
      ]) {
        expect(
          () =>
              mapper.options(_wire(), map: testMapScene().map, player: player),
          throwsFormatException,
        );
      }
    },
  );

  test('rejects target coordinates outside the map or below current fog', () {
    for (final visibility in [
      MapFogVisibilityView.hidden,
      MapFogVisibilityView.discovered,
    ]) {
      expect(
        () => mapper.options(
          _wire(),
          map: testMapScene().map,
          player: _player(visibility: visibility),
        ),
        throwsFormatException,
      );
    }
    expect(
      () => mapper.options(
        _wire(
          targets: const [
            AonwUnitAttackTarget(
              coordinate: AonwCoordinate(col: 9, row: 9),
              target: AonwUnitCombatTarget(unitId: 'enemy'),
            ),
          ],
        ),
        map: testMapScene().map,
        player: _player(enemyCoordinate: (col: 9, row: 9)),
      ),
      throwsFormatException,
    );
  });

  test(
    'constructed SDK values still fail closed for contradictions and duplicates',
    () {
      for (final wire in [
        AonwUnitAttackOptions(
          supportsAttack: false,
          canStartTargeting: true,
          rejectionCode: null,
          targets: const [],
        ),
        AonwUnitAttackOptions(
          supportsAttack: true,
          canStartTargeting: false,
          rejectionCode: null,
          targets: const [],
        ),
        AonwUnitAttackOptions(
          supportsAttack: true,
          canStartTargeting: true,
          rejectionCode: AonwCommandRejectionCode.attackerExhausted,
          targets: const [],
        ),
        AonwUnitAttackOptions(
          supportsAttack: true,
          canStartTargeting: false,
          rejectionCode: AonwCommandRejectionCode.movePathNotFound,
          targets: const [],
        ),
        AonwUnitAttackOptions(
          supportsAttack: true,
          canStartTargeting: false,
          rejectionCode: AonwCommandRejectionCode.attackerExhausted,
          targets: _wire().targets,
        ),
        _wire(targets: [_wire().targets[0], _wire().targets[0]]),
      ]) {
        expect(
          () =>
              mapper.options(wire, map: testMapScene().map, player: _player()),
          throwsFormatException,
        );
      }
    },
  );
}

AonwUnitAttackOptions _wire({List<AonwUnitAttackTarget>? targets}) =>
    AonwUnitAttackOptions(
      supportsAttack: true,
      canStartTargeting: true,
      rejectionCode: null,
      targets:
          targets ??
          const [
            AonwUnitAttackTarget(
              coordinate: AonwCoordinate(col: 1, row: 0),
              target: AonwUnitCombatTarget(unitId: 'enemy'),
            ),
            AonwUnitAttackTarget(
              coordinate: AonwCoordinate(col: 2, row: 1),
              target: AonwCityCombatTarget(cityId: 'enemy-city'),
            ),
          ],
    );

PlayerMapView _player({
  String enemyId = 'enemy',
  String enemyOwner = 'another-player',
  MapHexCoordinate enemyCoordinate = (col: 1, row: 0),
  String cityId = 'enemy-city',
  String cityOwner = 'another-player',
  MapHexCoordinate cityCoordinate = (col: 2, row: 1),
  MapFogVisibilityView visibility = MapFogVisibilityView.visible,
}) {
  final seed = testMapScene(units: [testVisibleUnit()]).player;
  return PlayerMapView(
    actorPlayerId: seed.actorPlayerId,
    stamp: seed.stamp,
    turnMode: seed.turnMode,
    participants: seed.participants,
    fog: MapFogView(
      enabled: true,
      discoveredHexes: visibility == MapFogVisibilityView.hidden
          ? const []
          : [enemyCoordinate, cityCoordinate],
      visibleHexes: visibility == MapFogVisibilityView.visible
          ? [enemyCoordinate, cityCoordinate]
          : const [],
    ),
    economy: seed.economy,
    research: seed.research,
    victory: seed.victory,
    turnView: seed.turnView,
    diplomacy: seed.diplomacy,
    units: [
      testVisibleUnit(),
      testVisibleUnit(
        id: enemyId,
        ownerPlayerId: enemyOwner,
        coordinate: enemyCoordinate,
      ),
    ],
    cities: [
      testCityView(
        id: cityId,
        ownerPlayerId: cityOwner,
        center: cityCoordinate,
        owned: false,
      ),
    ],
  );
}
