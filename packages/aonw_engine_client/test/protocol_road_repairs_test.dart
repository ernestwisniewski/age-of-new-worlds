import 'dart:convert';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

part 'protocol_improvement_repair_cases.dart';

const _start = {'col': 0, 'row': 1};
const _mid = {'col': 1, 'row': 0};
const _site = {'col': 2, 'row': 1};
const _path = [_start, _mid, _site];
const _plan = {'path': _path, 'turns': 2, 'cities': 2, 'units': 3};
const _stop = {'reason': 'enemyRange', 'endpoint': _site};
const _job = {
  'type': 'roadRepair',
  'target': _mid,
  'path': [_mid, _site],
  'remainingTurns': 2,
  'totalTurns': 2,
};

AonwWorkerOptionsResult _offers(
  Object? plans, {
  Map<String, Object?> extra = const {},
}) => _workerOptions({'repairPlans': plans, ...extra});

AonwWorkerOptionsResult _workerOptions(Map<String, Object?> extras) =>
    AonwWorkerOptionsResult.fromJson({
      'type': 'workerOptions',
      'unitId': 'crew',
      'stamp': {
        'revision': 8,
        'stateDigest': 'b' * 64,
        'mapHash': 'a' * 64,
        'rulesetHash': 'c' * 64,
      },
      'coordinate': _start,
      'improvements': const <Object?>[],
      'blockedImprovements': const <Object?>[],
      'canAssign': false,
      'canBuildRoad': false,
      'roadBuildTurns': null,
      'roadRejectionCode': 'worker_road_unavailable',
      'automation': null,
      ...extras,
    });

AonwPlayerUnitView _worker(
  Map<String, Object?> details, {
  String kind = 'worker',
}) => AonwPlayerUnitView.fromJson({
  'id': 'crew',
  'ownerPlayerId': 'one',
  'name': 'Worker',
  'kind': kind,
  'coordinate': _mid,
  'movementUnits': 0,
  'posture': 'active',
  'hitPoints': null,
  'maximumHitPoints': null,
  'carriedArtifactId': null,
  'threatenedHexes': const <Object?>[],
  'ownedDetails': {
    'canOfferCityFounding': false,
    'canExcavateArtifact': false,
    'canStoreArtifact': false,
    'army': const <Object?>[],
    'queuedPath': null,
    'merchantTradeRoute': null,
    'workerJob': null,
    'cityFoundingJob': null,
    'workerAssignment': null,
    'excavatingArtifactId': null,
    'workerBuildCharges': 1,
    'experiencePoints': 0,
    ...details,
  },
});

void main() {
  _improvementRepairCases();
  test('repair sends the chosen site but no preview metrics or route', () {
    const target = AonwCoordinate(col: 2, row: 1);
    AonwClientRequest order({
      AonwCoordinate site = target,
      String? city,
      bool? report,
      AonwCoordinate? bypass,
    }) => AonwWorkerRequest.buildRoad(
      expectedRevision: 8,
      unitId: 'crew',
      repair: site,
      destination: city,
      reportStop: report,
      bypass: bypass,
    );
    final data = jsonDecode(order().toJson()) as Map<String, Object?>;
    expect(data['request'], {
      'type': 'dispatch',
      'command': {
        'type': 'buildRoad',
        'expectedRevision': 8,
        'unitId': 'crew',
        'repair': _site,
      },
    });
    expect(() => order(city: 'camp'), throwsArgumentError);
    expect(() => order(bypass: target), throwsArgumentError);
    expect(() => order(report: true), throwsArgumentError);
    expect(() => order(report: false), throwsArgumentError);
    expect(
      () => order(site: const AonwCoordinate(col: -1, row: 1)),
      throwsArgumentError,
    );
  });

  test('repair offers preserve origin, arrival and current-turn repair', () {
    final offers = _offers([
      _plan,
      {
        ..._plan,
        'path': [_start],
        'turns': 0,
      },
    ]).repairPlans;
    expect(offers.first.cities, 2);
    expect(offers.first.units, 3);
    expect(offers.first.endpoint.col, 2);
    expect(offers.last.turns, 0);
    expect(() => offers.clear(), throwsUnsupportedError);
    expect(() => offers.first.path.clear(), throwsUnsupportedError);
  });

  test('rejects duplicate, non-adjacent, repeated or malformed repairs', () {
    for (final plans in [
      null,
      <Object?>[],
      [_plan, _plan],
      for (final bad in [
        {'turns': 1},
        {'units': 4097},
        {'cities': -1},
        {
          'path': [_mid, _start, _site],
        },
        {
          'path': [_start, _mid, _start],
        },
        {
          'path': [_start, _site],
          'turns': 1,
        },
        {
          'path': [
            _start,
            {'col': -1, 'row': 1},
          ],
          'turns': 1,
        },
        {'attacker': 'other'},
      ])
        [
          {..._plan, ...bad},
        ],
    ]) {
      expect(() => _offers(plans), throwsFormatException);
    }
  });

  test('pending repair and its interruption are separate private states', () {
    final unit = _worker({'workerJob': _job});
    final job = unit.workerJob! as AonwRoadConstructionJobView;
    expect(job.repair, isTrue);
    expect(job.path.last.col, 2);
    expect(job.remainingTurns, 2);
    final details = _worker({'repairStop': _stop}).ownedDetails!;
    expect(details.repairStop!.reason, AonwBypassStopReason.enemyRange);
    expect(details.repairStop!.endpoint.col, 2);
    expect(details.bypassStop, isNull);
    for (final invalid in [
      {'repairStop': null},
      {
        'repairStop': {..._stop, 'reason': 'anchorLost'},
      },
      {'repairStop': _stop, 'bypassStop': _stop},
      {'repairStop': _stop, 'workerJob': _job},
      {'repairStop': _stop, 'workerAssignment': _mid},
      {
        'workerJob': {..._job, 'totalTurns': 1},
      },
      {
        'workerJob': {..._job, 'remainingTurns': 1},
      },
      {
        'workerJob': {..._job, 'target': _start},
      },
      {
        'workerJob': {..._job, 'bypass': _site},
      },
    ]) {
      expect(() => _worker(invalid), throwsFormatException);
    }
    for (final state in [
      {'repairStop': _stop},
      {'workerJob': _job},
    ]) {
      expect(() => _worker(state, kind: 'warrior'), throwsFormatException);
    }
  });
}
