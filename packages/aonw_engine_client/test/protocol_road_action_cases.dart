part of 'protocol_unit_action_options_test.dart';

void _roadActionCases() {
  test('road orders use the same unit and revision locally and online', () {
    for (final (name, factory) in [
      ('pillageRoad', AonwClientRequest.pillageRoad),
      ('repairRoad', AonwClientRequest.repairRoad),
    ]) {
      final request = factory(expectedRevision: 8, unitId: 'unit-0');
      final command = {'type': name, 'expectedRevision': 8, 'unitId': 'unit-0'};
      expect(jsonDecode(request.toPlayerCommandJson()), command);
      expect(jsonDecode(request.toJson()), {
        'apiVersion': aonwClientApiVersion,
        'request': {'type': 'dispatch', 'command': command},
      });
    }
  });

  test('road orders are exclusive and require an available unit', () {
    for (final field in ['canPillageRoad', 'canRepairRoad']) {
      const impact = {'cities': 2, 'units': 3};
      final allowed = {..._options(), field: true, 'roadImpact': impact};
      final options = _parse(allowed);
      expect(options.roadImpact, (cities: 2, units: 3));
      expect(options.canPillageRoad, field == 'canPillageRoad');
      expect(options.canRepairRoad, field == 'canRepairRoad');
      for (final invalid in [
        {..._options(), field: true},
        {..._options(), 'roadImpact': impact},
        {...allowed, 'roadImpact': null},
        {
          ...allowed,
          'roadImpact': {'cities': 1},
        },
        {
          ...allowed,
          'roadImpact': {...impact, 'units': 4097},
        },
        {
          ...allowed,
          'roadImpact': {...impact, 'cities': -1},
        },
        {
          ...allowed,
          'roadImpact': {...impact, 'cities': 1.5},
        },
        {
          ...allowed,
          'roadImpact': {...impact, 'builder': 'foreign'},
        },
        {...allowed, field: 1},
        {...allowed, 'movementUnits': 0},
        {...allowed, 'isTurnSkipped': true, 'hasCancelableOrder': true},
        {...allowed, 'canPillageRoad': true, 'canRepairRoad': true},
        {
          ...allowed,
          'queuedMove': {'futureTurns': 1},
          'hasCancelableOrder': true,
        },
      ]) {
        expect(() => _parse(invalid), throwsFormatException);
      }
    }
  });
}
