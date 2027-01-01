import 'dart:convert';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('a city road sends only the destination in addition to the worker', () {
    expect(
      _request(
        AonwWorkerRequest.buildRoad(
          expectedRevision: 8,
          unitId: 'w1',
          destination: 'east',
        ),
      ),
      _command('buildRoad', 8, 'w1', {'destination': 'east'}),
    );
  });

  test(
    'a bypass sends the anchor and endpoint, never the client path or benefits',
    () {
      const target = AonwCoordinate(col: 1, row: 3);
      AonwClientRequest request(String? city) => AonwWorkerRequest.buildRoad(
        expectedRevision: 8,
        unitId: 'w1',
        destination: city,
        bypass: target,
      );
      expect(
        _request(request('east')),
        _command('buildRoad', 8, 'w1', {
          'destination': 'east',
          'bypass': {'col': 1, 'row': 3},
          'reportStop': true,
        }),
      );
      final legacy = AonwWorkerRequest.buildRoad(
        expectedRevision: 8,
        unitId: 'w1',
        destination: 'east',
        bypass: target,
        reportStop: false,
      );
      expect(
        _request(legacy),
        _command('buildRoad', 8, 'w1', {
          'destination': 'east',
          'bypass': {'col': 1, 'row': 3},
        }),
      );
      expect(
        () => AonwWorkerRequest.buildRoad(
          expectedRevision: 8,
          unitId: 'w1',
          destination: 'east',
          reportStop: true,
        ),
        throwsArgumentError,
      );
      expect(() => request(null), throwsArgumentError);
      expect(() => request(''), throwsArgumentError);
      expect(
        () => AonwWorkerRequest.buildRoad(
          expectedRevision: 8,
          unitId: 'w1',
          destination: 'east',
          bypass: const AonwCoordinate(col: -1, row: 3),
        ),
        throwsArgumentError,
      );
    },
  );

  test('serializes every current worker query and command exactly', () {
    expect(
      _request(AonwWorkerRequest.options(expectedRevision: 8, unitId: 'w1')),
      _query('workerOptions', 8, 'w1'),
    );
    expect(
      _request(
        AonwWorkerRequest.selectImprovement(
          expectedRevision: 8,
          unitId: 'w1',
          improvement: AonwFieldImprovementKind.farm,
        ),
      ),
      _command('selectWorkerImprovement', 8, 'w1', {'improvement': 'farm'}),
    );
    expect(
      _request(
        AonwWorkerRequest.confirmImprovement(
          expectedRevision: 8,
          unitId: 'w1',
          improvement: AonwFieldImprovementKind.farm,
        ),
      ),
      _command('confirmWorkerImprovement', 8, 'w1', {'improvement': 'farm'}),
    );
    expect(
      _request(AonwWorkerRequest.cancelJob(expectedRevision: 8, unitId: 'w1')),
      _command('cancelWorkerJob', 8, 'w1'),
    );
    expect(
      _request(
        AonwWorkerRequest.assignToHex(expectedRevision: 8, unitId: 'w1'),
      ),
      _command('assignWorkerToHex', 8, 'w1'),
    );
    expect(
      _request(
        AonwWorkerRequest.cancelAssignment(expectedRevision: 8, unitId: 'w1'),
      ),
      _command('cancelWorkerAssignment', 8, 'w1'),
    );
    expect(
      _request(AonwWorkerRequest.buildRoad(expectedRevision: 8, unitId: 'w1')),
      _command('buildRoad', 8, 'w1'),
    );
    expect(
      _request(AonwWorkerRequest.automate(expectedRevision: 8, unitId: 'w1')),
      _command('automateWorker', 8, 'w1'),
    );
  });

  test('parses complete engine-owned worker options', () {
    final result =
        AonwQueryResult.fromJson({
              'type': 'workerOptions',
              'stamp': _stamp,
              'unitId': 'w1',
              'coordinate': {'col': 1, 'row': 2},
              'improvements': [
                {
                  'improvement': 'farm',
                  'buildTurns': 3,
                  'yieldDelta': {
                    'food': 2,
                    'production': -1,
                    'gold': 0,
                    'defense': 0,
                  },
                  'recommended': true,
                },
              ],
              'blockedImprovements': [
                {
                  'improvements': ['riverFarm'],
                  'reason': 'requiresRiver',
                },
              ],
              'canAssign': false,
              'canBuildRoad': true,
              'roadBuildTurns': 2,
              'roadRejectionCode': null,
              'automation': {
                'target': {'col': 1, 'row': 2},
                'action': {'type': 'improve', 'improvement': 'farm'},
                'movementCostUnits': 0,
                'metrics': {
                  'tilesExamined': 3,
                  'legalityEvaluations': 57,
                  'routesPlanned': 2,
                },
              },
            })
            as AonwWorkerOptionsResult;

    expect(result.unitId, 'w1');
    expect((result.coordinate.col, result.coordinate.row), (1, 2));
    expect(
      result.improvements.single.improvement,
      AonwFieldImprovementKind.farm,
    );
    expect(result.improvements.single.buildTurns, 3);
    expect(result.improvements.single.recommended, isTrue);
    expect(result.improvements.single.yieldDelta.production, -1);
    expect(
      result.blockedImprovements.single.reason,
      AonwWorkerImprovementBlock.requiresRiver,
    );
    expect(() => result.blockedImprovements.clear(), throwsUnsupportedError);
    expect(result.canBuildRoad, isTrue);
    expect(result.roadBuildTurns, 2);
    expect(result.roadRejectionCode, isNull);
    expect(result.automation!.metrics.legalityEvaluations, 57);
  });

  test(
    'city plans are optional and reject ambiguous paths or duplicate cities',
    () {
      const start = {'col': 1, 'row': 2};
      const end = {'col': 2, 'row': 2};
      const plan = {
        'destination': 'east',
        'path': [start, end],
        'buildHexes': [end],
        'turns': 5,
        'gold': 2,
        'supply': 2,
      };
      AonwWorkerOptionsResult read(List<Object?> plans) =>
          AonwWorkerOptionsResult.fromJson({
            'type': 'workerOptions',
            'unitId': 'w1',
            'stamp': _stamp,
            'coordinate': start,
            'improvements': const <Object?>[],
            'blockedImprovements': const <Object?>[],
            'canAssign': false,
            'canBuildRoad': false,
            'roadBuildTurns': null,
            'roadRejectionCode': 'road_construction_city',
            'automation': null,
            'roadPlans': plans,
          });
      final result = read([plan]).roadPlans.single;
      expect(result.destination, 'east');
      expect(result.bypass, isNull);
      expect(result.restoredUnits, 0);
      expect((result.turns, result.gold, result.supply), (5, 2, 2));
      expect(result.path, hasLength(2));
      expect(result.buildHexes.single.col, 2);
      expect(() => result.path.clear(), throwsUnsupportedError);
      expect(() => read([plan, plan]), throwsFormatException);
      const bypass = {...plan, 'bypass': end, 'restoredUnits': 0};
      Map<String, Object?> detour(int col, int row) {
        final target = {'col': col, 'row': row};
        return {
          ...plan,
          'path': [start, target],
          'buildHexes': [target],
          'bypass': target,
          'restoredUnits': 2,
        };
      }

      final routes = [plan, bypass, detour(1, 3), detour(1, 1)];
      final choices = read(routes).roadPlans;
      expect(choices[1].restoredUnits, 0);
      expect(choices.last.restoredUnits, 2);
      expect(choices.last.bypass?.row, 1);
      expect(() => read([...routes, bypass]), throwsFormatException);
      expect(() => read([...routes, detour(0, 2)]), throwsFormatException);
      for (final invalid in [
        {
          ...plan,
          'path': [end],
        },
        {
          ...plan,
          'path': [start, end, start],
        },
        {
          ...plan,
          'buildHexes': [end, start],
        },
        {...plan, 'buildHexes': <Object?>[]},
        {...plan, 'turns': 0},
        {...plan, 'gold': -1},
        {...plan, 'other': true},
        {...plan, 'restoredUnits': 2},
        {...plan, 'bypass': end},
        {...bypass, 'bypass': null},
        {...bypass, 'bypass': start},
        {
          ...bypass,
          'buildHexes': [start],
        },
        {...bypass, 'restoredUnits': -1},
        {...bypass, 'restoredUnits': 4097},
        detour(-1, 0),
        detour(0, 0x80000000),
      ]) {
        expect(() => read([invalid]), throwsFormatException);
      }
    },
  );

  test('active road jobs preserve the route from the present hex', () {
    const hex = {'col': 0, 'row': 2};
    const job = {
      'type': 'roadConstruction',
      'target': hex,
      'remainingTurns': 1,
      'totalTurns': 3,
    };
    final ordinary =
        AonwWorkerJobView.fromJson(job) as AonwRoadConstructionJobView;
    expect(ordinary.destination, isNull);
    expect(ordinary.path, isEmpty);
    final active =
        AonwWorkerJobView.fromJson({
              ...job,
              'destination': 'east',
              'path': [hex],
            })
            as AonwRoadConstructionJobView;
    expect(active.destination, 'east');
    expect(active.path.single.row, 2);
    expect(active.bypass, isNull);
    const detour = {
      ...job,
      'destination': 'east',
      'path': [hex],
      'bypass': hex,
    };
    final bypass =
        AonwWorkerJobView.fromJson(detour) as AonwRoadConstructionJobView;
    expect(bypass.bypass?.row, 2);
    for (final invalid in [
      {...job, 'destination': 'east'},
      {...job, 'bypass': hex},
      {...detour, 'bypass': null},
      {
        ...detour,
        'bypass': {'col': 1, 'row': 2},
      },
      {
        ...job,
        'path': [hex],
      },
      {...job, 'destination': 'east', 'path': <Object?>[]},
      {
        ...job,
        'destination': 'east',
        'path': [
          {'col': 0, 'row': 1},
        ],
      },
    ]) {
      expect(() => AonwWorkerJobView.fromJson(invalid), throwsFormatException);
    }
  });

  test(
    'road forecasts allow undisclosed reasons but reject contradictions',
    () {
      final blocked = <String, Object?>{
        'type': 'workerOptions',
        'stamp': _stamp,
        'unitId': 'w1',
        'coordinate': {'col': 1, 'row': 2},
        'improvements': const <Object?>[],
        'blockedImprovements': const <Object?>[],
        'canAssign': false,
        'canBuildRoad': false,
        'roadBuildTurns': null,
        'roadRejectionCode': 'road_construction_city',
        'automation': null,
      };
      AonwWorkerOptionsResult read(Map<String, Object?> overrides) =>
          AonwWorkerOptionsResult.fromJson({...blocked, ...overrides});
      expect(
        read({}).roadRejectionCode,
        AonwCommandRejectionCode.roadConstructionCity,
      );
      expect(read({'roadRejectionCode': null}).roadRejectionCode, isNull);
      expect(
        () => read({'roadRejectionCode': 'stale_revision'}),
        throwsFormatException,
      );
      expect(() => read({'roadBuildTurns': 1}), throwsFormatException);
      expect(
        () => read({'canBuildRoad': true, 'roadBuildTurns': 1}),
        throwsFormatException,
      );
      for (final turns in [null, 0, -1, 0x100000000]) {
        expect(
          () => read({
            'canBuildRoad': true,
            'roadBuildTurns': turns,
            'roadRejectionCode': null,
          }),
          throwsFormatException,
        );
      }
    },
  );

  test('worker options reject incomplete and unknown values', () {
    for (final reason in [null, 1, 'unrecognized']) {
      expect(
        () => AonwWorkerBlockedImprovement.fromGroup({
          'improvements': ['farm'],
          'reason': reason,
        }),
        throwsFormatException,
      );
    }
    expect(
      () => AonwWorkerBlockedImprovement.fromGroup({
        'improvements': <String>[],
        'reason': 'notControlled',
      }),
      throwsFormatException,
    );
    final group = AonwWorkerBlockedImprovement.fromGroup({
      'improvements': ['mine', 'farm'],
      'reason': 'notControlled',
    });
    expect(group.map((item) => item.improvement), [
      AonwFieldImprovementKind.mine,
      AonwFieldImprovementKind.farm,
    ]);
    expect(
      group.map((item) => item.reason),
      everyElement(AonwWorkerImprovementBlock.notControlled),
    );
    expect(
      () => AonwWorkerImprovementOption.fromJson({'improvement': 'farm'}),
      throwsFormatException,
    );
    expect(
      () => AonwQueryResult.fromJson({
        'type': 'workerOptions',
        'stamp': _stamp,
        'unitId': 'w1',
        'coordinate': {'col': 1, 'row': 2},
        'improvements': const <Object?>[],
        'blockedImprovements': const <Object?>[],
        'canAssign': false,
        'canBuildRoad': false,
        'roadBuildTurns': null,
        'roadRejectionCode': null,
        'automation': null,
        'clientFallback': true,
      }),
      throwsFormatException,
    );
  });
}

Map<String, Object?> _request(AonwClientRequest request) =>
    (jsonDecode(request.toJson()) as Map<String, Object?>)['request']!
        as Map<String, Object?>;

Map<String, Object?> _query(String type, int revision, String unitId) => {
  'type': 'query',
  'query': {'type': type, 'expectedRevision': revision, 'unitId': unitId},
};

Map<String, Object?> _command(
  String type,
  int revision,
  String unitId, [
  Map<String, Object?> fields = const {},
]) => {
  'type': 'dispatch',
  'command': {
    'type': type,
    'expectedRevision': revision,
    'unitId': unitId,
    ...fields,
  },
};

const _stamp = <String, Object?>{
  'revision': 8,
  'stateDigest':
      'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
  'mapHash': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  'rulesetHash':
      'cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc',
};
