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
      final allowed = {..._options(), field: true};
      final options = _parse(allowed);
      expect(options.canPillageRoad, field == 'canPillageRoad');
      expect(options.canRepairRoad, field == 'canRepairRoad');
      for (final invalid in [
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
