part of 'protocol_unit_action_options_test.dart';

const _lifecycle = ['match_finished', 'turn_player_not_active'];
const _overflow = 'state_revision_overflow';
const _noJob = 'worker_job_not_active';
const _noAssignment = 'worker_assignment_not_active';

Map<String, Object?> _facts({
  String? job = _noJob,
  String? assignment = _noAssignment,
}) => {
  'workerJobCancelRejectionCode': job,
  'workerAssignmentCancelRejectionCode': assignment,
};

Map<String, Object?> _withFacts(
  Map<String, Object?> facts, {
  String? generic,
}) => {
  ..._options(),
  'hasCancelableOrder': true,
  ...facts,
  'canCancel': generic == null,
  'cancelRejectionCode': generic,
};

void _unitOrderFactsCases() {
  _orderShapeCases();
  _workerCancellationCases();
  _orderConsistencyCases();
  _queuedMoveCases();
}

void _orderShapeCases() {
  test(
    'selected unit response rejects obsolete and duplicate order fields',
    () {
      for (final field in [
        'activeOrder',
        'orderFacts',
        'pendingSelection',
        'hasFoundingDraft',
      ]) {
        expect(
          () => _parse({..._options(), field: null}),
          throwsFormatException,
          reason: field,
        );
      }
    },
  );

  test('worker cancellation coexists with skip and queued movement', () {
    final result = _parse({
      ..._withFacts(_facts(job: null)),
      'isTurnSkipped': true,
      'queuedMove': {'futureTurns': 3},
      'canHeal': true,
      'hitPoints': 4,
    });
    expect(result.workerJobCancelRejectionCode, isNull);
    expect(result.isTurnSkipped, isTrue);
    expect(result.queuedMove!.futureTurns, 3);
    expect(result.canHeal, isTrue);
    expect(result.hitPoints, 4);
    expect(result.maximumHitPoints, 10);
  });
}

void _workerCancellationCases() {
  for (final (field, wrongSlot) in [
    ('workerJobCancelRejectionCode', _noAssignment),
    ('workerAssignmentCancelRejectionCode', _noJob),
  ]) {
    test('$field accepts only command-specific blockers', () {
      for (final invalid in [
        wrongSlot,
        'stale_revision',
        'unit_busy',
        'worker_not_controlled',
        'unit_not_controlled',
        'unit_definition_missing',
        'road_construction_existing_road',
        'future_blocker',
      ]) {
        expect(
          () => _parse(_withFacts({..._facts(), field: invalid})),
          throwsFormatException,
          reason: invalid,
        );
      }
    });
  }
  test('both worker preflights are independent of generic cancellation', () {
    for (final (job, assignment) in [
      (null, _noAssignment),
      (_noJob, null),
      (null, null),
    ]) {
      final facts = _facts(job: job, assignment: assignment);
      for (final generic in [null, 'unit_definition_missing']) {
        final result = _parse({
          ..._withFacts(facts, generic: generic),
          if (generic != null) 'maximumMovementUnits': null,
        });
        expect(result.workerJobCancelRejectionCode?.wireCode, job);
        expect(
          result.workerAssignmentCancelRejectionCode?.wireCode,
          assignment,
        );
        expect(result.cancelRejectionCode?.wireCode, generic);
        expect(result.canCancel, generic == null);
      }
    }
  });

  test('a lifecycle blocker takes precedence over both worker slots', () {
    for (final blocker in _lifecycle) {
      final both = _facts(job: blocker, assignment: blocker);
      for (final hasOrder in [false, true]) {
        final result = _parse({
          ..._withFacts(both, generic: blocker),
          'hasCancelableOrder': hasOrder,
        });
        expect(result.workerJobCancelRejectionCode?.wireCode, blocker);
        expect(result.workerAssignmentCancelRejectionCode?.wireCode, blocker);
      }
      for (final invalid in [
        _withFacts(both),
        _withFacts(_facts(), generic: blocker),
        _withFacts(_facts(job: blocker), generic: blocker),
        _withFacts(_facts(assignment: blocker), generic: blocker),
        _withFacts(
          both,
          generic: _lifecycle.firstWhere((other) => other != blocker),
        ),
      ]) {
        expect(() => _parse(invalid), throwsFormatException);
      }
    }
  });
}

void _orderConsistencyCases() {
  test('overflow only blocks cancellation of a present worker slot', () {
    for (final (job, assignment) in [
      (_overflow, _noAssignment),
      (_noJob, _overflow),
      (_overflow, _overflow),
    ]) {
      final facts = _facts(job: job, assignment: assignment);
      for (final generic in [_overflow, 'unit_definition_missing']) {
        final result = _parse(_withFacts(facts, generic: generic));
        expect(result.workerJobCancelRejectionCode?.wireCode, job);
        expect(
          result.workerAssignmentCancelRejectionCode?.wireCode,
          assignment,
        );
      }
      expect(() => _parse(_withFacts(facts)), throwsFormatException);
      expect(
        () => _parse({
          ..._withFacts(facts, generic: _overflow),
          'hasCancelableOrder': false,
        }),
        throwsFormatException,
      );
    }
    for (final invalid in [
      _facts(job: null, assignment: _overflow),
      _facts(job: _overflow, assignment: null),
    ]) {
      for (final generic in [_overflow, 'unit_definition_missing']) {
        expect(
          () => _parse(_withFacts(invalid, generic: generic)),
          throwsFormatException,
        );
      }
    }
    for (final invalid in [_facts(job: null), _facts(assignment: null)]) {
      expect(
        () => _parse(_withFacts(invalid, generic: _overflow)),
        throwsFormatException,
      );
    }
  });

  test('disclosed activity implies the broad cancellation fact', () {
    for (final extra in [
      _facts(job: null),
      _facts(assignment: null),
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
    final result = _parse({..._options(), 'hasCancelableOrder': true});
    expect(result.workerJobCancelRejectionCode?.wireCode, _noJob);
    expect(result.workerAssignmentCancelRejectionCode?.wireCode, _noAssignment);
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
