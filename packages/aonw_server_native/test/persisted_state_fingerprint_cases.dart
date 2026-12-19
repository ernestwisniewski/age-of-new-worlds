part of 'identity_test.dart';

enum _PersistedBoundary {
  playerCommand,
  submitTurn,
  systemCommand,
  prepareTimeout,
  playerQuery,
  projection,
}

enum _FingerprintCase {
  oldBehavior4,
  explicitNull,
  empty,
  missing,
  wrongType,
  previousApi,
}

void _persistedStateFingerprintTests() {
  group('persisted canonical state behavior identity', () {
    late _ServerNativeFixture fixture;
    setUpAll(() => fixture = _ServerNativeFixture());
    tearDownAll(() => fixture.world.close());

    for (final boundary in _PersistedBoundary.values) {
      test('${boundary.name} accepts the createMatch fingerprint', () {
        final response = _invokePersistedBoundary(
          fixture,
          boundary,
          _persistedBoundaryRequest(fixture, boundary),
        );
        _expectCurrentBoundaryResponse(fixture, boundary, response);
      });
      for (final invalid in _FingerprintCase.values) {
        test('${boundary.name} rejects ${invalid.name} before success', () {
          final request = _persistedBoundaryRequest(fixture, boundary);
          _invalidateFingerprint(request, invalid, fixture.behaviorFingerprint);
          expect(
            () => _invokePersistedBoundary(fixture, boundary, request),
            throwsA(
              isA<AonwServerNativeException>().having(
                (error) => error.code,
                'code',
                _fingerprintFailureCode(invalid),
              ),
            ),
          );
        });
      }
    }
    test('fortified query exposes independent cancellation facts', () {
      final command = _invokePersistedBoundary(
        fixture,
        _PersistedBoundary.playerCommand,
        _persistedBoundaryRequest(fixture, _PersistedBoundary.playerCommand),
      );
      final applied = _object(
        command.requireSuccess('commandApplied')['result'],
      );
      final state = _object(applied['state']);
      final request = _persistedBoundaryRequest(
        fixture,
        _PersistedBoundary.playerQuery,
      );
      request['state'] = state;
      request['query'] = {
        'type': 'unitActionOptions',
        'unitId': 'unit-1',
        'expectedRevision': state['revision'],
      };
      final response = _invokePersistedBoundary(
        fixture,
        _PersistedBoundary.playerQuery,
        request,
      );
      final outcome = _object(
        response.requireSuccess('playerQueryExecuted')['result'],
      );
      expect(outcome['status'], 'success');
      final options = _object(outcome['result']);
      expect(options['canHeal'], isFalse);
      expect(options.keys, contains('queuedMove'));
      expect(options['queuedMove'], isNull);
      expect(options['hasCancelableOrder'], isTrue);
      expect(options['isTurnSkipped'], isFalse);
      expect(options['canCancel'], isTrue);
      expect(options.keys, isNot(contains('activeOrder')));
      expect(options.keys, isNot(contains('orderFacts')));
      expect(options['workerJobCancelRejectionCode'], 'worker_job_not_active');
      expect(
        options['workerAssignmentCancelRejectionCode'],
        'worker_assignment_not_active',
      );
    });
  });
}

String _fingerprintFailureCode(_FingerprintCase invalid) => switch (invalid) {
  _FingerprintCase.oldBehavior4 ||
  _FingerprintCase.explicitNull ||
  _FingerprintCase.empty => 'behavior_fingerprint_mismatch',
  _FingerprintCase.missing || _FingerprintCase.wrongType => 'invalid_request',
  _FingerprintCase.previousApi => 'unsupported_api_version',
};

void _invalidateFingerprint(
  Map<String, Object?> request,
  _FingerprintCase invalid,
  String current,
) {
  switch (invalid) {
    case _FingerprintCase.oldBehavior4:
      request['behaviorFingerprint'] = _oldBehaviorFingerprint(current);
    case _FingerprintCase.explicitNull:
      request['behaviorFingerprint'] = null;
    case _FingerprintCase.empty:
      request['behaviorFingerprint'] = '';
    case _FingerprintCase.missing:
      request.remove('behaviorFingerprint');
    case _FingerprintCase.wrongType:
      request['behaviorFingerprint'] = 17;
    case _FingerprintCase.previousApi:
      request['apiVersion'] = aonwServerHostApiVersion - 1;
  }
}

Map<String, Object?> _persistedBoundaryRequest(
  _ServerNativeFixture fixture,
  _PersistedBoundary boundary,
) {
  final request = fixture.persistedRequest();
  final revision = fixture.state['revision'];
  switch (boundary) {
    case _PersistedBoundary.playerCommand:
      request.addAll({
        'authenticatedActorPlayerId': 'player-1',
        'command': {
          'type': 'fortifyUnit',
          'expectedRevision': revision,
          'unitId': 'unit-1',
        },
        'initialEventOffset': 0,
        'activityHistories': <Map<String, Object?>>[],
      });
    case _PersistedBoundary.submitTurn:
      request.addAll({
        'authenticatedActorPlayerId': 'player-1',
        'expectedRevision': revision,
        'initialEventOffset': 0,
        'activityHistories': <Map<String, Object?>>[],
      });
    case _PersistedBoundary.systemCommand:
      request.addAll({
        'command': {
          'type': 'kickParticipant',
          'expectedRevision': revision,
          'playerId': 'player-2',
          'reason': 'timeout',
          'timeoutStreak': 3,
        },
        'initialEventOffset': 0,
        'activityHistories': <Map<String, Object?>>[],
      });
    case _PersistedBoundary.prepareTimeout:
      request.addAll({
        'expectedRevision': revision,
        'nextTurnStartedAt': '2026-09-27T12:00:00Z',
      });
    case _PersistedBoundary.playerQuery:
      request.addAll({
        'authenticatedActorPlayerId': 'player-1',
        'activityHistory': null,
        'query': {
          'type': 'activityHistory',
          'expectedRevision': revision,
          'beforeSequence': null,
          'category': null,
        },
      });
    case _PersistedBoundary.projection:
      break;
  }
  return request;
}

AonwServerHostResponse _invokePersistedBoundary(
  _ServerNativeFixture fixture,
  _PersistedBoundary boundary,
  Map<String, Object?> request,
) {
  final json = jsonEncode(request);
  final host = fixture.host;
  final world = fixture.world;
  return switch (boundary) {
    _PersistedBoundary.playerCommand => host.applyPlayerCommandJson(
      world,
      json,
    ),
    _PersistedBoundary.submitTurn => host.submitTurnJson(world, json),
    _PersistedBoundary.systemCommand => host.applySystemCommandJson(
      world,
      json,
    ),
    _PersistedBoundary.prepareTimeout => host.prepareTurnTimeoutJson(
      world,
      json,
    ),
    _PersistedBoundary.playerQuery => host.queryPlayerJson(world, json),
    _PersistedBoundary.projection => host.projectStateJson(world, json),
  };
}

void _expectCurrentBoundaryResponse(
  _ServerNativeFixture fixture,
  _PersistedBoundary boundary,
  AonwServerHostResponse response,
) {
  expect(response.value['apiVersion'], aonwServerHostApiVersion);
  switch (boundary) {
    case _PersistedBoundary.prepareTimeout:
      expect(
        response.requireSuccess('turnTimeoutPrepared')['command'],
        isNotNull,
      );
    case _PersistedBoundary.playerQuery:
      final result = _object(
        response.requireSuccess('playerQueryExecuted')['result'],
      );
      expect(result['status'], 'success');
      expect(_object(result['result'])['type'], 'activityHistory');
    case _PersistedBoundary.projection:
      final result = _object(
        response.requireSuccess('stateProjected')['result'],
      );
      expect(_object(result['stamp'])['revision'], fixture.state['revision']);
      expect(result['recipients'], hasLength(2));
    case _PersistedBoundary.playerCommand ||
        _PersistedBoundary.submitTurn ||
        _PersistedBoundary.systemCommand:
      final result = _object(
        response.requireSuccess('commandApplied')['result'],
      );
      expect(result['rejection'], isNull);
      expect(
        _object(result['state'])['revision'],
        greaterThan(fixture.state['revision'] as int),
      );
  }
}
