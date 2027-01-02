import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

part 'protocol_army_supply_cases.dart';
part 'protocol_army_supply_map_cases.dart';
part 'protocol_improvement_action_cases.dart';
part 'protocol_road_action_cases.dart';
part 'protocol_unit_order_facts_cases.dart';

void main() {
  _armySupplyCases();
  _armySupplyMapCases();
  _improvementActionCases();
  _roadActionCases();
  _unitOrderFactsCases();
  test('selected unit query keeps API, revision and unit identity', () {
    final request = AonwClientRequest.unitActionOptions(
      expectedRevision: 8,
      unitId: 'unit-0',
    );
    const query = {
      'type': 'unitActionOptions',
      'expectedRevision': 8,
      'unitId': 'unit-0',
    };
    expect(jsonDecode(request.toJson()), {
      'apiVersion': aonwClientApiVersion,
      'request': {'type': 'query', 'query': query},
    });
    expect(jsonDecode(request.toPlayerQueryJson()), query);
  });

  test('query response preserves permissions, blockers, skip and movement', () {
    final response = AonwClientResponse.parse(
      jsonEncode({
        'apiVersion': aonwClientApiVersion,
        'outcome': {
          'status': 'success',
          'response': {'type': 'query', 'result': _options()},
        },
      }),
    ).require<AonwQueryResponse>();
    final ready = response.result as AonwUnitActionOptionsResult;
    expect(ready.stamp.revision, 8);
    expect(ready.unitId, 'unit-0');
    expect(ready.canFortify, isTrue);
    expect(ready.canSkip, isTrue);
    expect(ready.canCancel, isTrue);
    expect(ready.canHeal, isFalse);
    expect(ready.hitPoints, 10);
    expect(ready.maximumHitPoints, 10);
    expect(
      ready.workerJobCancelRejectionCode,
      AonwCommandRejectionCode.workerJobNotActive,
    );
    expect(
      ready.workerAssignmentCancelRejectionCode,
      AonwCommandRejectionCode.workerAssignmentNotActive,
    );
    expect(ready.queuedMove, isNull);
    expect(ready.hasCancelableOrder, isFalse);
    expect(ready.isTurnSkipped, isFalse);
    expect(ready.movementUnits, 12);
    expect(ready.maximumMovementUnits, 16);
    expect(ready.movementUnitsPerPoint, 2);
    expect(ready.attack.rejectionCode, isNull);
    expect(ready.attack.supportsAttack, isTrue);
    expect(ready.attack.targets.single.coordinate.col, 2);
    expect(ready.attack.targets.single.target, isA<AonwUnitCombatTarget>());
    final busy = _parse({
      ..._options(),
      'canFortify': false,
      'fortifyRejectionCode': 'unit_busy',
      'hasCancelableOrder': true,
      'isTurnSkipped': true,
    });
    expect(busy.canFortify, isFalse);
    expect(busy.fortifyRejectionCode, AonwCommandRejectionCode.unitBusy);
    expect(busy.canSkip, isTrue);
    expect(busy.canCancel, isTrue);
    expect(busy.hasCancelableOrder, isTrue);
    expect(busy.isTurnSkipped, isTrue);
  });

  test('selected health is a complete positive u32 pair or unavailable', () {
    AonwUnitActionOptionsResult parse(Object? current, Object? maximum) =>
        _parse({
          ..._options(),
          'hitPoints': current,
          'maximumHitPoints': maximum,
        });
    final missing = parse(null, null);
    expect(missing.hitPoints, isNull);
    expect(missing.maximumHitPoints, isNull);
    for (final (current, maximum) in [
      (null, 8),
      (8, null),
      (0, 10),
      (-1, 10),
      (9, 8),
      (1, 0x100000000),
      (2.5, 3),
      (1, '10'),
    ]) {
      expect(() => parse(current, maximum), throwsFormatException);
    }
  });

  test('every query field is required and unknown fields are rejected', () {
    for (final field in _options().keys) {
      expect(
        () => _parse(_options()..remove(field)),
        throwsFormatException,
        reason: field,
      );
    }
    expect(
      () => _parse({..._options(), 'futureGameplayRule': true}),
      throwsFormatException,
    );
  });

  test('query scalars have exact types and movement scale is positive', () {
    for (final (field, invalid) in [
      ('type', 1),
      ('stamp', null),
      ('unitId', null),
      ('canFortify', 1),
      ('canSkip', 'true'),
      ('canCancel', null),
      ('canHeal', 1),
      ('workerJobCancelRejectionCode', false),
      ('workerAssignmentCancelRejectionCode', 1),
      ('queuedMove', <Object?>[]),
      ('fortifyRejectionCode', 1),
      ('skipRejectionCode', false),
      ('cancelRejectionCode', 1),
      ('isTurnSkipped', 1),
      ('hasCancelableOrder', null),
      ('movementUnits', -1),
      ('movementUnits', 0.5),
      ('maximumMovementUnits', false),
      ('maximumMovementUnits', -1),
      ('movementUnitsPerPoint', 0),
      ('movementUnitsPerPoint', -1),
      ('movementUnitsPerPoint', 0.5),
    ]) {
      expect(
        () => _parse({..._options(), field: invalid}),
        throwsFormatException,
        reason: '$field=$invalid',
      );
    }
    final absentDefinition = _parse({
      ..._options(),
      'maximumMovementUnits': null,
      'movementUnits': 0,
      'movementUnitsPerPoint': 3,
    });
    expect(absentDefinition.maximumMovementUnits, isNull);
    expect(absentDefinition.movementUnits, 0);
    expect(absentDefinition.movementUnitsPerPoint, 3);
  });

  test('routine permissions reject contradictory and unrelated blockers', () {
    for (final action in ['fortify', 'skip', 'cancel']) {
      final permission = 'can${action[0].toUpperCase()}${action.substring(1)}';
      for (final blocker in [
        'unit_busy',
        'future_blocker',
        'move_path_not_found',
      ]) {
        expect(
          () => _parse({..._options(), '${action}RejectionCode': blocker}),
          throwsFormatException,
          reason: '$action enabled with $blocker',
        );
      }
      expect(
        () => _parse({..._options(), permission: false}),
        throwsFormatException,
        reason: '$action disabled without blocker',
      );
      for (final blocker in [
        'match_finished',
        'turn_player_not_active',
        'unit_not_controlled',
        'state_revision_overflow',
      ]) {
        final value = _parse({
          ..._options(),
          permission: false,
          '${action}RejectionCode': blocker,
          if (action == 'cancel' && _lifecycle.contains(blocker))
            ..._facts(job: blocker, assignment: blocker),
        });
        expect(value, isA<AonwUnitActionOptionsResult>());
      }
    }
    for (final (action, blocker) in [
      ('skip', 'unit_busy'),
      ('fortify', 'unit_definition_missing'),
    ]) {
      final permission = 'can${action[0].toUpperCase()}${action.substring(1)}';
      expect(
        () => _parse({
          ..._options(),
          permission: false,
          '${action}RejectionCode': blocker,
        }),
        throwsFormatException,
      );
    }
  });

  test('only idle unsupplied units can report a known return stop', () {
    AonwOwnedUnitDetails read(
      Object? reason, [
      Map<String, Object?> changes = const {},
    ]) => AonwOwnedUnitDetails.fromJson({
      ..._ownedDetails,
      'needsArmySupply': true,
      'supplyReturnStop': reason,
      ...changes,
    });
    for (final stop in AonwSupplyReturnStop.values) {
      expect(read(stop.name).supplyReturnStop, stop);
    }
    expect(
      AonwOwnedUnitDetails.fromJson(_ownedDetails).supplyReturnStop,
      isNull,
    );
    for (final invalid in [
      null,
      3,
      'lost',
      true,
      {'blockade': null},
    ]) {
      expect(() => read(invalid), throwsFormatException);
    }
    for (final order in [
      'queuedPath',
      'merchantTradeRoute',
      'workerAssignment',
      'workerJob',
      'cityFoundingJob',
      'excavatingArtifactId',
    ]) {
      expect(
        () => read('blockade', {order: 'conflict'}),
        throwsFormatException,
      );
    }
    for (final supplied in [false, true]) {
      expect(
        () => AonwOwnedUnitDetails.fromJson({
          ..._ownedDetails,
          if (supplied) 'hasArmySupply': true,
          'supplyReturnStop': 'supplyLost',
        }),
        throwsFormatException,
      );
    }
  });

  test('only an idle worker can carry an exact bypass stop', () {
    const endpoint = {'col': 1, 'row': 2};
    const stop = {'reason': 'anchorLost', 'endpoint': endpoint};
    AonwPlayerUnitView read(
      Object? report, {
      String kind = 'worker',
      String posture = 'active',
      Map<String, Object?> changes = const {},
    }) => AonwPlayerUnitView.fromJson({
      'id': 'crew',
      'ownerPlayerId': 'one',
      'name': 'Worker',
      'kind': kind,
      'coordinate': const {'col': 0, 'row': 0},
      'movementUnits': 12,
      'posture': posture,
      'hitPoints': null,
      'maximumHitPoints': null,
      'carriedArtifactId': null,
      'threatenedHexes': const <Object?>[],
      'ownedDetails': {..._ownedDetails, 'bypassStop': report, ...changes},
    });

    expect(AonwOwnedUnitDetails.fromJson(_ownedDetails).bypassStop, isNull);
    for (final reason in AonwBypassStopReason.values) {
      final result = read({
        ...stop,
        'reason': reason.name,
      }).ownedDetails!.bypassStop!;
      expect(result.reason, reason);
      expect(result.endpoint.col, 1);
      expect(result.endpoint.row, 2);
    }
    for (final invalid in [
      null,
      'blocked',
      [stop],
      {'reason': 'blockade'},
      {...stop, 'reason': 'other'},
      {...stop, 'reason': null},
      {
        ...stop,
        'endpoint': {'col': -1, 'row': 0},
      },
      {
        ...stop,
        'endpoint': {'col': 1, 'row': 0, 'extra': true},
      },
      {...stop, 'privateTarget': 'enemy'},
    ]) {
      expect(() => read(invalid), throwsFormatException);
    }
    for (final conflict in [
      {'hasArmySupply': true},
      {'needsArmySupply': true},
      {'workerAssignment': endpoint},
      {'workerJob': 'busy'},
      {'queuedPath': 'busy'},
    ]) {
      expect(() => read(stop, changes: conflict), throwsFormatException);
    }
    expect(() => read(stop, kind: 'warrior'), throwsFormatException);
    expect(() => read(stop, posture: 'autoWorking'), throwsFormatException);
  });

  test('only owned details carry one sparse true supply flag', () {
    final none = AonwOwnedUnitDetails.fromJson(_ownedDetails);
    expect(none.hasArmySupply, isFalse);
    expect(none.needsArmySupply, isFalse);
    for (final field in ['hasArmySupply', 'needsArmySupply']) {
      AonwOwnedUnitDetails details(Object? flag) =>
          AonwOwnedUnitDetails.fromJson({..._ownedDetails, field: flag});
      final unit = details(true);
      expect(unit.hasArmySupply, field == 'hasArmySupply');
      expect(unit.needsArmySupply, field == 'needsArmySupply');
      for (final invalid in [false, null, 1, 'true']) {
        expect(() => details(invalid), throwsFormatException);
      }
      expect(() => _parse({..._options(), field: true}), throwsFormatException);
    }
    expect(
      () => AonwOwnedUnitDetails.fromJson({
        ..._ownedDetails,
        'hasArmySupply': true,
        'needsArmySupply': true,
      }),
      throwsFormatException,
    );
  });

  test('owned unit details no longer carry selected unit query fields', () {
    final value = AonwOwnedUnitDetails.fromJson(_ownedDetails);
    expect(value.canOfferCityFounding, isFalse);
    expect(value.canExcavateArtifact, isFalse);
    expect(value.canStoreArtifact, isFalse);
    for (final field in ['canFortify', 'isTurnSkipped', 'hasCancelableOrder']) {
      expect(
        () => AonwOwnedUnitDetails.fromJson({..._ownedDetails, field: true}),
        throwsFormatException,
      );
    }
  });
}

AonwUnitActionOptionsResult _parse(Map<String, Object?> source) =>
    AonwQueryResult.fromJson(source) as AonwUnitActionOptionsResult;

Map<String, Object?> _options() => {
  'type': 'unitActionOptions',
  'stamp': {
    'revision': 8,
    'stateDigest': 'b' * 64,
    'mapHash': 'a' * 64,
    'rulesetHash': 'c' * 64,
  },
  'unitId': 'unit-0',
  'canFortify': true,
  'canPillageRoad': false,
  'canRepairRoad': false,
  'canSkip': true,
  'canCancel': true,
  'canHeal': false,
  'hitPoints': 10,
  'maximumHitPoints': 10,
  ..._facts(),
  'queuedMove': null,
  'fortifyRejectionCode': null,
  'skipRejectionCode': null,
  'cancelRejectionCode': null,
  'isTurnSkipped': false,
  'hasCancelableOrder': false,
  'movementUnits': 12,
  'maximumMovementUnits': 16,
  'movementUnitsPerPoint': 2,
  'attack': {
    'supportsAttack': true,
    'rejectionCode': null,
    'targets': [
      {
        'coordinate': {'col': 2, 'row': 3},
        'target': {'type': 'unit', 'unitId': 'enemy'},
      },
    ],
  },
};

const _ownedDetails = {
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
};
