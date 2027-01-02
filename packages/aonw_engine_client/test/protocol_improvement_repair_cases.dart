part of 'protocol_road_repairs_test.dart';

void _improvementRepairCases() {
  const oil = {
    'action': 'repair',
    'improvement': 'oilWell',
    'yields': {'food': 0, 'production': 2, 'gold': 1, 'defense': 0},
    'resource': 'oil',
    'amountPerTurn': 1,
  };
  const offer = {'path': _path, 'turns': 2, 'impact': oil, 'shortage': true};
  const farm = {
    'action': 'repair',
    'improvement': 'farm',
    'yields': {'food': 2, 'production': 0, 'gold': 0, 'defense': 0},
    'amountPerTurn': 0,
  };

  AonwWorkerOptionsResult read(Object? plans) =>
      _offers([_plan], extra: {'improvementRepairPlans': plans});

  test('plan sends only a revision, worker and site to either host', () {
    AonwClientRequest order(int col) => AonwWorkerRequest.planImprovementRepair(
      unitId: 'crew',
      expectedRevision: 8,
      target: AonwCoordinate(col: col, row: 1),
    );
    const command = {
      'type': 'planImprovementRepair',
      'expectedRevision': 8,
      'unitId': 'crew',
      'target': _site,
    };
    expect(jsonDecode(order(2).toPlayerCommandJson()), command);
    expect(jsonDecode(order(2).toJson()), {
      'apiVersion': aonwClientApiVersion,
      'request': {'type': 'dispatch', 'command': command},
    });
    expect(() => order(-1), throwsArgumentError);
  });

  test(
    'overlapping offers retain separate effects and independent endpoints',
    () {
      final offers = read([
        offer,
        {
          'path': [_start],
          'turns': 0,
          'impact': farm,
          'shortage': false,
        },
      ]);
      final plans = offers.improvementRepairPlans;
      expect(offers.repairPlans.single.endpoint.col, plans.first.endpoint.col);
      expect(plans.first.impact.resource, AonwResourceType.oil);
      expect(plans.first.shortage, isTrue);
      expect(plans.last.turns, 0);
      expect(plans.last.impact.yields.food, 2);
      expect(plans.last.shortage, isFalse);
      expect(() => plans.clear(), throwsUnsupportedError);
      expect(() => plans.first.path.clear(), throwsUnsupportedError);
      expect(_offers([_plan]).improvementRepairPlans, isEmpty);
    },
  );

  test('a busy bypass worker cannot also be offered either kind of repair', () {
    const review = {
      'bypassReview': {
        'reason': 'onTrack',
        'turns': 6,
        'segments': 2,
        'restoredUnits': 1,
      },
    };
    const field = {
      'improvementRepairPlans': [offer],
    };
    expect(_workerOptions(review).bypassReview, isNotNull);
    final options = _workerOptions(field);
    expect(options.improvementRepairPlans.single.shortage, isTrue);
    expect(options.repairPlans, isEmpty);
    expect(() => _offers([_plan], extra: review), throwsFormatException);
    expect(() => _workerOptions({...review, ...field}), throwsFormatException);
  });

  test(
    'field offers reject mismatched routes, foreign effects and impossible shortages',
    () {
      for (final plans in [
        null,
        <Object?>[],
        [offer, offer],
        List.filled(9, offer),
        for (final bad in [
          {'turns': 1},
          {
            'path': [_mid, _site],
            'turns': 1,
          },
          {
            'path': [_start, _site],
            'turns': 1,
          },
          {'impact': farm},
          {
            'impact': {...oil, 'action': 'pillage'},
          },
          {
            'impact': {...farm, 'action': 'pillage'},
            'shortage': false,
          },
          {'shortage': 1},
          {'shortage': null},
          {'ownerId': 'other'},
        ])
          [
            {...offer, ...bad},
          ],
      ]) {
        expect(() => read(plans), throwsFormatException);
      }
    },
  );

  test(
    'pending job and private interruption are tied to the correct repair layer',
    () {
      final job = {
        ..._job,
        'type': 'improvementRepair',
        'improvement': 'oilWell',
      };
      final pending =
          _worker({'workerJob': job}).workerJob! as AonwRoadConstructionJobView;
      expect(pending.repair, isTrue);
      expect(pending.repairedImprovement, AonwFieldImprovementKind.oilWell);
      expect(pending.path.last.col, 2);
      expect(pending.remainingTurns, 2);
      final road =
          _worker({'workerJob': _job}).workerJob!
              as AonwRoadConstructionJobView;
      expect(road.repairedImprovement, isNull);
      const stopped = {'improvementRepairStop': _stop};
      final details = _worker(stopped).ownedDetails!;
      expect(
        details.improvementRepairStop!.reason,
        AonwBypassStopReason.enemyRange,
      );
      expect(details.repairStop, isNull);
      for (final invalid in [
        {
          'workerJob': {...job, 'improvement': 'camp'},
        },
        {
          'workerJob': {..._job, 'type': 'improvementRepair'},
        },
        {
          'workerJob': {...job, 'type': 'roadRepair'},
        },
        {
          'workerJob': {...job, 'remainingTurns': 0},
        },
        {
          'workerJob': {...job, 'target': _start},
        },
        {'improvementRepairStop': null},
        {
          'improvementRepairStop': {..._stop, 'reason': 'anchorLost'},
        },
        {...stopped, 'repairStop': _stop},
        {...stopped, 'bypassStop': _stop},
        {...stopped, 'workerJob': job},
        {...stopped, 'workerAssignment': _mid},
      ]) {
        expect(() => _worker(invalid), throwsFormatException);
      }
      expect(() => _worker(stopped, kind: 'warrior'), throwsFormatException);
      expect(
        () => _worker({'workerJob': job}, kind: 'warrior'),
        throwsFormatException,
      );
    },
  );
}
