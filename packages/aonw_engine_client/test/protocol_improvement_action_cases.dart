part of 'protocol_unit_action_options_test.dart';

void _improvementActionCases() {
  const yields = {'food': 2, 'production': 0, 'gold': 1, 'defense': 0};
  const pillage = {
    'action': 'pillage',
    'improvement': 'riverFarm',
    'yields': yields,
    'amountPerTurn': 0,
  };
  const repair = {
    'yields': yields,
    'action': 'repair',
    'improvement': 'bauxiteMine',
    'resource': 'aluminium',
    'amountPerTurn': 1,
  };
  test('field orders have the same unit and revision on both hosts', () {
    for (final (name, factory) in [
      ('pillageImprovement', AonwClientRequest.pillageImprovement),
      ('repairImprovement', AonwClientRequest.repairImprovement),
    ]) {
      final order = factory(expectedRevision: 8, unitId: 'guard');
      final command = {'type': name, 'expectedRevision': 8, 'unitId': 'guard'};
      expect(jsonDecode(order.toPlayerCommandJson()), command);
      expect(jsonDecode(order.toJson()), {
        'apiVersion': aonwClientApiVersion,
        'request': {'type': 'dispatch', 'command': command},
      });
    }
  });

  test('the field forecast may coexist with a road on the same tile', () {
    expect(_parse(_options()).improvementImpact, isNull);
    final raid = _parse({
      ..._options(),
      'canPillageRoad': true,
      'roadImpact': {'cities': 0, 'units': 0},
      'improvementImpact': pillage,
    });
    expect(raid.canPillageRoad, isTrue);
    expect(raid.canPillageImprovement, isTrue);
    expect(raid.canRepairImprovement, isFalse);
    expect(raid.improvementImpact!.yields.food, 2);
    expect(raid.improvementImpact!.resource, isNull);
    final restore = _parse({..._options(), 'improvementImpact': repair});
    expect(restore.canRepairImprovement, isTrue);
    expect(restore.canPillageImprovement, isFalse);
    expect(restore.improvementImpact!.resource, AonwResourceType.aluminium);
    expect(restore.improvementImpact!.amountPerTurn, 1);
    expect(
      restore.improvementImpact!.improvement,
      AonwFieldImprovementKind.bauxiteMine,
    );
  });

  test(
    'reject malformed offers, conflicting actions and private deposit leaks',
    () {
      for (final bad in [
        null,
        {...pillage, 'improvement': 'camp'},
        {...pillage, 'action': 'build'},
        {
          ...pillage,
          'yields': {...yields, 'food': -1},
        },
        {
          ...pillage,
          'yields': {...yields, 'gold': 0x100000000},
        },
        {...pillage, 'amountPerTurn': 1},
        {...repair, 'resource': 'oil'},
        {...repair, 'action': 'pillage'},
        {...repair, 'amountPerTurn': 0},
        {...repair, 'amountPerTurn': 2},
        {...repair, 'owner': 'player-2'},
      ]) {
        expect(
          () => _parse({..._options(), 'improvementImpact': bad}),
          throwsFormatException,
        );
      }
      for (final extra in [
        {'movementUnits': 0},
        {'hasCancelableOrder': true},
        {
          'canRepairRoad': true,
          'roadImpact': {'cities': 1, 'units': 0},
        },
      ]) {
        expect(
          () => _parse({..._options(), 'improvementImpact': pillage, ...extra}),
          throwsFormatException,
        );
      }
    },
  );

  test('damage is sparse and independent of field ownership', () {
    const field = {
      'coordinate': {'col': 2, 'row': 1},
      'ownedByRecipient': false,
      'improvement': 'mine',
    };
    expect(AonwFieldImprovementView.fromJson(field).pillaged, isFalse);
    const damaged = {...field, 'pillaged': true};
    expect(AonwFieldImprovementView.fromJson(damaged).pillaged, isTrue);
    for (final bad in [
      {...damaged, 'improvement': 'fishingBoats'},
      for (final value in [false, null, 1, 'true'])
        {...field, 'pillaged': value},
    ]) {
      expect(
        () => AonwFieldImprovementView.fromJson(bad),
        throwsFormatException,
      );
    }
  });
}
