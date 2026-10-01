part of 'protocol_unit_action_options_test.dart';

void _activeUnitOrderCases() {
  _activeOrderShapeCases();
  _activeOrderCommandCases();
  _activeOrderFactCases();
  _queuedMoveCases();
}

void _activeOrderShapeCases() {
  test('active order requires exact fields and known typed values', () {
    final order = _order('workerJob', 'workerJobCancel');
    for (final field in order.keys) {
      expect(
        () => _parse(_withOrder({...order}..remove(field))),
        throwsFormatException,
        reason: 'missing $field',
      );
    }
    for (final malformed in [
      {...order, 'unexpected': null},
      {...order, 'kind': null},
      {...order, 'kind': 'queuedMove'},
      {...order, 'cancelCommand': 1},
      {...order, 'cancelCommand': 'cancel'},
      {...order, 'cancellationRejectionCode': false},
      {...order, 'cancellationRejectionCode': 'future_blocker'},
    ]) {
      expect(
        () => _parse(_withOrder(malformed)),
        throwsFormatException,
        reason: malformed.toString(),
      );
    }
  });
}

void _activeOrderCommandCases() {
  for (final kind in AonwActiveUnitOrderKind.values) {
    final expected = switch (kind) {
      AonwActiveUnitOrderKind.workerJob => 'workerJobCancel',
      AonwActiveUnitOrderKind.workerAssignment => 'workerAssignmentCancel',
      _ => 'unitCancel',
    };
    test('${kind.name} preserves its exact native cancellation command', () {
      final wire = _withOrder(_order(kind.name, expected));
      wire['canHeal'] = kind == AonwActiveUnitOrderKind.healing;
      final order = _parse(wire).activeOrder!;
      expect(order.kind, kind);
      expect(order.cancelCommand.name, expected);
      expect(order.cancellationRejectionCode, isNull);
      for (final command in AonwActiveUnitOrderCancelCommand.values) {
        if (command.name == expected) continue;
        expect(
          () =>
              _parse({...wire, 'activeOrder': _order(kind.name, command.name)}),
          throwsFormatException,
          reason: command.name,
        );
      }
    });
  }
  _activeOrderBlockerCases();
}

void _activeOrderBlockerCases() {
  for (final (kind, command) in [
    ('other', 'unitCancel'),
    ('workerJob', 'workerJobCancel'),
    ('workerAssignment', 'workerAssignmentCancel'),
  ]) {
    test('$command admits only its projected cancellation blockers', () {
      for (final code in [
        'match_finished',
        'turn_player_not_active',
        'state_revision_overflow',
      ]) {
        final value = _parse({
          ..._withOrder(_order(kind, command, blocker: code)),
          'canCancel': false,
          'cancelRejectionCode': code,
        });
        expect(value.activeOrder!.cancellationRejectionCode!.wireCode, code);
      }
      for (final code in [
        'unit_not_controlled',
        'stale_revision',
        'unit_busy',
        'worker_job_not_active',
        'worker_assignment_not_active',
        'worker_not_controlled',
        'road_construction_existing_road',
      ]) {
        expect(
          () => _parse(_withOrder(_order(kind, command, blocker: code))),
          throwsFormatException,
          reason: code,
        );
      }
    });
  }
}

void _activeOrderFactCases() {
  test(
    'typed cancellation can be available while generic cancellation fails',
    () {
      for (final (kind, command) in [
        ('workerJob', 'workerJobCancel'),
        ('workerAssignment', 'workerAssignmentCancel'),
      ]) {
        final wire = {
          ..._withOrder(_order(kind, command)),
          'canCancel': false,
          'cancelRejectionCode': 'unit_definition_missing',
          'maximumMovementUnits': null,
        };
        final value = _parse(wire);
        expect(value.canCancel, isFalse);
        expect(value.activeOrder!.cancellationRejectionCode, isNull);
        expect(
          () => _parse({
            ...wire,
            'activeOrder': _order(
              kind,
              command,
              blocker: 'unit_definition_missing',
            ),
          }),
          throwsFormatException,
        );
      }
    },
  );
  _genericOrderFactCases();
  _parallelOrderFactCases();
}

void _genericOrderFactCases() {
  test('generic descriptor preserves the generic cancellation blocker', () {
    final wire = {
      ..._withOrder(
        _order('other', 'unitCancel', blocker: 'unit_definition_missing'),
      ),
      'canCancel': false,
      'cancelRejectionCode': 'unit_definition_missing',
      'maximumMovementUnits': null,
    };
    expect(
      _parse(wire).activeOrder!.cancellationRejectionCode,
      AonwCommandRejectionCode.unitDefinitionMissing,
    );
    for (final blocker in [null, 'match_finished']) {
      expect(
        () => _parse({
          ...wire,
          'activeOrder': _order('other', 'unitCancel', blocker: blocker),
        }),
        throwsFormatException,
      );
    }
  });
  test('healing and fortification agree with the independent injury fact', () {
    for (final (kind, healing) in [
      ('healing', true),
      ('fortification', false),
    ]) {
      final wire = {
        ..._withOrder(_order(kind, 'unitCancel')),
        'canHeal': healing,
      };
      expect(_parse(wire).canHeal, healing);
      expect(
        () => _parse({...wire, 'canHeal': !healing}),
        throwsFormatException,
      );
    }
    expect(_parse({..._options(), 'canHeal': true}).activeOrder, isNull);
    expect(
      _parse({
        ..._withOrder(_order('workerJob', 'workerJobCancel')),
        'canHeal': true,
        'canFortify': false,
        'fortifyRejectionCode': 'unit_busy',
      }).canHeal,
      isTrue,
    );
  });
}

void _parallelOrderFactCases() {
  test('exclusive order, queued move and skip may all coexist', () {
    final value = _parse({
      ..._withOrder(_order('workerJob', 'workerJobCancel')),
      'queuedMove': {'futureTurns': 3},
      'isTurnSkipped': true,
    });
    expect(value.activeOrder!.kind, AonwActiveUnitOrderKind.workerJob);
    expect(value.queuedMove!.futureTurns, 3);
    expect(value.isTurnSkipped, isTrue);
    for (final extra in [
      {
        'queuedMove': {'futureTurns': null},
        'isTurnSkipped': true,
      },
      {'hasCancelableOrder': true},
    ]) {
      final ordinary = _parse({
        ..._options(),
        'hasCancelableOrder': true,
        ...extra,
      });
      expect(ordinary.activeOrder, isNull);
    }
  });
  test('order, movement and skip imply the broad cancellation fact', () {
    for (final extra in [
      {'activeOrder': _order('workerJob', 'workerJobCancel')},
      {
        'queuedMove': {'futureTurns': null},
      },
      {'isTurnSkipped': true},
    ]) {
      expect(
        () => _parse({..._options(), ...extra}),
        throwsFormatException,
        reason: extra.toString(),
      );
    }
  });
}

void _queuedMoveCases() {
  test('queued movement preserves native future ETA without arithmetic', () {
    for (final turns in [null, 1, 7, 0xffffffff]) {
      final result = _parse({
        ..._options(),
        'hasCancelableOrder': true,
        'queuedMove': {'futureTurns': turns},
      });
      expect(result.queuedMove, isNotNull);
      expect(result.queuedMove!.futureTurns, turns);
      expect(result.activeOrder, isNull);
    }
  });
  test(
    'queued movement requires exact fields and nullable positive u32 ETA',
    () {
      for (final malformed in [
        <String, Object?>{},
        {'futureTurns': null, 'unexpected': null},
        for (final value in [0, -1, 1.5, '2', true, 0x100000000])
          {'futureTurns': value},
      ]) {
        expect(
          () => _parse({
            ..._options(),
            'hasCancelableOrder': true,
            'queuedMove': malformed,
          }),
          throwsFormatException,
          reason: malformed.toString(),
        );
      }
    },
  );
}

Map<String, Object?> _order(String kind, String command, {String? blocker}) => {
  'kind': kind,
  'cancelCommand': command,
  'cancellationRejectionCode': blocker,
};

Map<String, Object?> _withOrder(Map<String, Object?> order) => {
  ..._options(),
  'hasCancelableOrder': true,
  'activeOrder': order,
};
